(ns solution (:require [clojure.string :as str]))

(defn parse [text]
  (let [sections (str/split (str/replace (str/trim text) "\r\n" "\n") #"\n\n" -1)]
    (when (or (not= 2 (count sections)) (not (re-matches #"[A-Za-z0-9]+" (second sections))))
      (throw (ex-info "Expected rules, a blank line, and one molecule" {})))
    [(mapv (fn [line]
             (let [match (re-matches #"([A-Za-z0-9]+) => ([A-Za-z0-9]+)" line)]
               (when-not match (throw (ex-info "Invalid replacement rule" {})))
               (vec (rest match))))
           (str/split (first sections) #"\n" -1))
     (second sections)]))

(defn atoms [text]
  (let [tokens (vec (re-seq #"[A-Z][a-z]?|e" text))]
    (when (and (seq tokens) (= (apply str tokens) text)) tokens)))

(defn replacements [word left right]
  (for [i (range (inc (- (count word) (count left))))
        :when (= left (subs word i (+ i (count left))))]
    (str (subs word 0 i) right (subs word (+ i (count left))))))

(defn reverse-search [rules target]
  (when (some (fn [[a b]] (< (count b) (count a))) rules)
    (throw (ex-info "Raw-string search requires nonshrinking rules" {})))
  (let [shrink (apply max 1 (map (fn [[a b]] (- (count b) (count a))) rules))
        heuristic #(quot (+ (dec (count %)) (dec shrink)) shrink)
        queue (java.util.PriorityQueue.
               11 (reify java.util.Comparator
                    (compare [_ a b] (compare (first a) (first b)))))
        best (atom {target 0})]
    (.add queue [(heuristic target) 0 target])
    (loop []
      (when-let [[_ cost word] (.poll queue)]
        (cond
          (not= cost (get @best word)) (recur)
          (= word "e") cost
          :else (do
                  (doseq [[left right] rules
                          next (replacements word right left)
                          :when (< (inc cost) (get @best next Long/MAX_VALUE))]
                    (swap! best assoc next (inc cost))
                    (.add queue [(+ (inc cost) (heuristic next)) (inc cost) next]))
                  (recur)))))))

(defn compile-grammar [rules ids]
  (reduce
   (fn [grammar [left right]]
     (let [children (mapv ids right) parent (ids (first left))]
       (if (= 1 (count children))
         (update-in grammar [:units (first children)] (fnil conj []) parent)
         (loop [grammar grammar parent parent children children weight 1]
           (if (= 2 (count children))
             (update-in grammar [:binary (first children)] (fnil conj [])
                        [parent (second children) weight])
             (let [next (:size grammar)]
               (recur (-> grammar
                          (update :size inc)
                          (update-in [:binary (first children)] (fnil conj []) [parent next weight]))
                      next (subvec children 1) 0)))))))
   {:size (count ids) :units {} :binary {}} rules))

(defn ancestors [child units]
  (loop [queue (conj clojure.lang.PersistentQueue/EMPTY child) costs {child 0}]
    (if (empty? queue) costs
        (let [current (peek queue)
              parents (remove #(contains? costs %) (get units current))]
          (recur (into (pop queue) parents)
                 (reduce #(assoc %1 %2 (inc (costs current))) costs parents))))))

(defn relax [costs symbol cost] (update costs symbol #(if % (min % cost) cost)))

(defn chart-minimum [rules target]
  (let [symbols (distinct (concat ["e"] target (mapcat #(apply concat %) rules)))
        ids (zipmap symbols (range))
        {:keys [size units binary]} (compile-grammar rules ids)
        ;; Unit closure handles cycles. Only one binarised edge costs a rewrite.
        closure (mapv #(ancestors % units) (range size))
        n (count target) stride (inc n) chart (object-array (* stride stride))]
    (doseq [length (range 1 (inc n)) start (range (inc (- n length)))]
      (let [end (+ start length)
            base (reduce
                  (fn [cell split]
                    (let [right (aget chart (+ (* split stride) end))]
                      (reduce-kv
                       (fn [cell child cost]
                         (reduce (fn [cell [parent sibling weight]]
                                   (if-some [other (get right sibling)]
                                     (relax cell parent (+ cost other weight)) cell))
                                 cell (get binary child)))
                       cell (aget chart (+ (* start stride) split)))))
                  (if (= length 1) {(ids (nth target start)) 0} {})
                  (range (inc start) end))
            closed (reduce-kv
                    (fn [cell child cost]
                      (reduce-kv (fn [cell parent weight] (relax cell parent (+ cost weight)))
                                 cell (nth closure child))) base base)]
        (aset chart (+ (* start stride) end) closed)))
    (get (aget chart n) (ids "e"))))

(defn minimum [rules target]
  (let [token-rules (mapv (fn [[a b]] [(atoms a) (atoms b)]) rules)
        token-target (atoms target)
        symbols (concat token-target (mapcat second token-rules))
        safe (and token-target
                  (every? (fn [[a b]] (and (= 1 (count a)) (seq b))) token-rules)
                  (every? (fn [[left _]]
                            (and (every? #(or (= left %) (not (str/includes? % left))) symbols)
                                 ;; A two-letter LHS can also straddle X + e.
                                 (not (and (= 2 (count left)) (str/ends-with? left "e")
                                           (some #{(subs left 0 1)} symbols) (some #{"e"} symbols))))) rules))]
    (if safe (chart-minimum token-rules token-target) (reverse-search rules target))))

(defn solve [text]
  (or (apply minimum (parse text)) (throw (ex-info "Molecule cannot be derived from e" {}))))

(def sample "H => HO\nH => OH\nO => HH\ne => H\ne => O\n\n")
(assert (= 3 (solve (str sample "HOH"))))
(assert (= 6 (solve (str sample "HOHOHO"))))
(assert (= 2 (solve "e => AB\nAB => ABA\n\nABA")))
(assert (= 1 (solve "e => ABCD\n\nABCD")))
(assert (= 2 (solve "e => He\nH => HO\n\nHOe")))
(assert (= 2 (solve "e => H2O\nH => OO\n\nOO2O")))
(assert (= 4 (solve "e => BH\nB => H\nH => e\nHe => ZZ\n\nZZ")))

(def choices [["e" "A"] ["e" "B"] ["A" "AA"] ["A" "B"] ["B" "AB"] ["B" "A"]])
;; Every subset, including unit cycles and unreachable words, checked against BFS.
(doseq [mask (range 64)]
  (let [rules (vec (keep-indexed (fn [i r] (when (bit-test mask i) r)) choices))
        distances
        (loop [queue (conj clojure.lang.PersistentQueue/EMPTY "e") costs {"e" 0}]
          (if (empty? queue) costs
              (let [word (peek queue)
                    next (distinct (for [[a b] rules next (replacements word a b)
                                         :when (and (<= (count next) 3) (not (contains? costs next)))] next))]
                (recur (into (pop queue) next) (reduce #(assoc %1 %2 (inc (costs word))) costs next)))))]
    (doseq [length (range 1 4) bits (range (bit-shift-left 1 length))]
      (let [word (apply str (for [i (range length)] (if (bit-test bits i) "B" "A")))]
        (assert (= (minimum rules word) (get distances word)))))))
(println (str "Clojure: " (solve (slurp "../input.txt"))))
