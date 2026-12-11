(require '[clojure.string :as str])
(defn safe? [pairs]
  (let [generators (set (map #(quot % 4) pairs))]
    (every? #(or (= (quot % 4) (mod % 4)) (not (generators (mod % 4)))) pairs)))
(defn solve [text extra]
  (let [lines (str/split-lines (str/trim text)) _ (assert (= 4 (count lines)))
        elements (reduce (fn [items [floor line]]
                           (assert (str/starts-with? line (str "The " (["first" "second" "third" "fourth"] floor) " floor contains ")))
                           (reduce (fn [items [_ name kind]]
                                     (let [k (if (= kind "generator") 0 1) p (get items name [nil nil])]
                                       (assert (nil? (p k))) (assoc items name (assoc p k floor)))) items (re-seq #"([a-z]+)(?:-compatible)? (generator|microchip)" line))) {} (map-indexed vector lines))
        _ (assert (and (seq elements) (every? #(every? some? %) (vals elements))))
        pairs (mapv (fn [[g m]] (+ (* 4 g) m)) (vals elements))
        pairs (vec (sort (if extra (into pairs [0 0]) pairs))) _ (assert (safe? pairs))
        start [0 pairs]]
    (loop [queue (conj clojure.lang.PersistentQueue/EMPTY [start 0]) seen #{start}]
      (assert (seq queue) "No solution")
      (let [[[e pairs] d] (peek queue)]
        (if (every? #{15} pairs) d
            (let [items (vec (for [i (range (count pairs)) k [0 1] :when (= e (if (zero? k) (quot (pairs i) 4) (mod (pairs i) 4)))] (+ (* 2 i) k)))
                  next (for [dest [(dec e) (inc e)] :when (and (<= 0 dest 3) (or (> dest e) (some #(or (< (quot % 4) e) (< (mod % 4) e)) pairs)))
                             a (range (count items)) b (range a (count items))
                             :let [move (fn [ps item] (update ps (quot item 2) + (* (- dest e) (if (even? item) 4 1))))
                                   moved (move pairs (items a)) moved (if (= a b) moved (move moved (items b)))
                                   state [dest (vec (sort moved))]]
                             :when (and (safe? moved) (not (seen state)))] state)
                  next (distinct next)]
              (recur (reduce #(conj %1 [%2 (inc d)]) (pop queue) next) (into seen next))))))))
(def sample "The first floor contains a hydrogen-compatible microchip and a lithium-compatible microchip.\nThe second floor contains a hydrogen generator.\nThe third floor contains a lithium generator.\nThe fourth floor contains nothing relevant.")
(assert (= 11 (solve sample false)))
(println "Clojure:" (solve (slurp "../input.txt") (= "02" (.getName (java.io.File. (System/getProperty "user.dir"))))))
