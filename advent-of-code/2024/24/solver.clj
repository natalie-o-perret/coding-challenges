(ns crossed-wires
  (:require [clojure.string :as str]))

(defn parse [source]
  (let [sections (str/split (str/trim (str/replace source "\r" "")) #"\n\n")]
    (assert (= 2 (count sections)))
    (let [initial (mapv #(str/split % #": ") (str/split-lines (sections 0)))
          _ (assert (every? #(and (= 2 (count %)) (#{"0" "1"} (% 1))) initial))
          values (into {} (map (fn [[name bit]] [name (parse-long bit)]) initial))
          gates (mapv #(str/split % #"\s+") (str/split-lines (sections 1)))
          names (concat (keys values) (map #(nth % 4) gates))]
      (assert (= (count initial) (count values)))
      (assert (= (count names) (count (set names))))
      (assert (every? (fn [g] (and (= 5 (count g)) (= "->" (g 3)) (#{"AND" "OR" "XOR"} (g 1)) ((set names) (g 0)) ((set names) (g 2)))) gates))
      [values (mapv (fn [[a op b _ out]] [a op b out]) gates)])))

(defn evaluate [initial gates]
  (let [values
        (loop [values initial, pending gates]
          (if (empty? pending) values
              (let [[next rest]
                    (reduce (fn [[vs todo] [a op b out :as g]]
                              (if (and (contains? vs a) (contains? vs b))
                                [(assoc vs out (({"AND" bit-and "OR" bit-or "XOR" bit-xor} op) (vs a) (vs b))) todo]
                                [vs (conj todo g)]))
                            [values []] pending)]
                (assert (< (count rest) (count pending)) "cyclic circuit")
                (recur next rest))))
        outputs (filter (fn [[name _]] (str/starts-with? name "z")) values)
        indices (map #(parse-long (subs (first %) 1)) outputs)]
    (assert (= (set indices) (set (range (count outputs)))))
    (assert (= (count indices) (count (set indices))))
    (reduce +' 0N (map (fn [[name bit]] (*' bit (bigint (.shiftLeft java.math.BigInteger/ONE (int (parse-long (subs name 1))))))) outputs))))

(defn repair [values gates pair-count]
  (let [names (fn [prefix] (vec (sort (filter #(str/starts-with? % prefix) (keys values)))))
        xs (names "x"), ys (names "y")
        n (count xs)
        _ (assert (and (pos? n) (= n (count ys))))
        wire (fn [prefix i] (str prefix (format (str "%0" (dec (count (first xs))) "d") i)))
        _ (assert (and (= xs (mapv #(wire "x" %) (range n))) (= ys (mapv #(wire "y" %) (range n)))))
        key (fn [op a b] [op (vec (sort [a b]))])
        index (into {} (map-indexed (fn [i [a op b _]] [(key op a b) i]) gates))
        _ (assert (= (count index) (count gates)))
        find-gate (fn [op a b] (get index (key op a b)))
        basic (mapv (fn [x y] [(find-gate "XOR" x y) (find-gate "AND" x y)]) xs ys)
        _ (assert (every? #(every? some? %) basic))
        original (mapv #(nth % 3) gates)
        _ (assert (= (set (filter #(str/starts-with? % "z") original)) (set (map #(wire "z" %) (range (inc n))))))
        seen (atom #{})]
    (letfn [(search [outputs used swaps]
              (let [state [outputs used]]
                (when-not (@seen state)
                  (swap! seen conj state)
                  (let [producers (zipmap outputs (range))]
                    (letfn [(apply-requirements [requirements]
                              (let [trial
                                    (reduce (fn [state [producer target]]
                                              (when state
                                                (let [[out touched pairs] state, current (out producer)]
                                                  (cond
                                                    (= current target) state
                                                    (or (touched current) (touched target) (not (contains? producers target)) (= pair-count (count pairs))) (reduced nil)
                                                    :else [(assoc out producer target (.indexOf ^java.util.List out target) current)
                                                           (conj touched current target) (conj pairs [current target])]))))
                                            [outputs used swaps] requirements)]
                                (when (and trial (not= outputs (first trial))) (apply search trial))))
                            (backtrack [alternatives requirements]
                              (or (when (seq requirements) (apply-requirements requirements))
                                  (some (fn [[op a b paired]]
                                          (some (fn [[u gate-op v _]]
                                                  (when (and (= op gate-op) (contains? producers u) (contains? producers v) (or (not paired) (some? (find-gate "AND" u v))))
                                                    (or (apply-requirements [[a u] [b v]]) (apply-requirements [[a v] [b u]])))) gates))
                                        (reverse alternatives))))
                            (walk [bit carry alternatives]
                              (if (= bit n)
                                (cond
                                  (not= (outputs carry) (wire "z" n)) (backtrack alternatives [[carry (wire "z" n)]])
                                  ;; Every sum and carry recurrence matches for all input values.
                                  (= pair-count (count swaps)) swaps
                                  :else (backtrack alternatives []))
                                (let [[p g] (basic bit)
                                      alternatives (conj alternatives ["XOR" p carry true])
                                      s (find-gate "XOR" (outputs p) (outputs carry))
                                      h (find-gate "AND" (outputs p) (outputs carry))]
                                  (cond
                                    (or (nil? s) (nil? h)) (backtrack alternatives [])
                                    (not= (outputs s) (wire "z" bit)) (backtrack alternatives [[s (wire "z" bit)]])
                                    :else (let [alternatives (conj alternatives ["OR" g h false])
                                                next-carry (find-gate "OR" (outputs g) (outputs h))]
                                            (if (nil? next-carry) (backtrack alternatives []) (walk (inc bit) next-carry alternatives)))))))]
                      (let [[p carry] (basic 0)]
                        (if (not= (outputs p) (wire "z" 0))
                          (apply-requirements [[p (wire "z" 0)]])
                          (walk 1 carry []))))))))]
      (if-let [pairs (search original #{} [])]
        (str/join "," (sort (mapcat identity pairs)))
        (throw (ex-info "no disjoint ripple-adder repair" {}))))))

(defn self-test []
  (let [values (into {} (for [[p value] [["x" 5] ["y" 6]], i (range 4)] [(format "%s%02d" p i) (bit-and 1 (bit-shift-right value i))]))
        gates (vec (concat [["x00" "XOR" "y00" "z00"] ["x00" "AND" "y00" "c01"]]
                           (mapcat (fn [i]
                                     (let [[x y p g h c] (map #(format "%s%02d" % i) ["x" "y" "p" "g" "h" "c"])]
                                       [[x "XOR" y p] [x "AND" y g] [p "XOR" c (format "z%02d" i)] [p "AND" c h] [g "OR" h (if (= i 3) "z04" (format "c%02d" (inc i)))]])) (range 1 4))))
        swaps (into {} (mapcat (fn [[a b]] [[a b] [b a]]) [["z00" "z01"] ["z02" "z03"] ["p01" "g01"] ["p02" "g02"]]))
        broken (mapv (fn [[a op b out]] [a op b (get swaps out out)]) gates)]
    (assert (= 11N (evaluate values gates)))
    (assert (= "" (repair values gates 0)))
    (assert (= "g01,g02,p01,p02,z00,z01,z02,z03" (repair values broken 4)))
    (doseq [x (range 16), y (range 16)]
      (let [inputs (into {} (for [[p value] [["x" x] ["y" y]], i (range 4)] [(format "%s%02d" p i) (bit-and 1 (bit-shift-right value i))]))]
        (assert (= (+ x y) (evaluate inputs gates)))))))
