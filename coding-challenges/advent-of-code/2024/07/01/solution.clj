(require '[clojure.string :as str])
(defn possible? [target ns concat?]
  (if (= 1 (count ns)) (= target (first ns))
      (let [n (first ns) rest (next ns) scale (reduce *' 1 (repeat (count (str n)) 10))]
        (or (and (>= target n) (possible? (-' target n) rest concat?))
            (and (zero? n) (zero? target))
            (and (pos? n) (zero? (mod target n)) (possible? (quot target n) rest concat?))
            (and concat? (= n (mod target scale)) (possible? (quot target scale) rest concat?))))))
(defn solve [source part2]
  (reduce +' 0 (for [line (remove str/blank? (str/split-lines source))
                     :let [fields (str/split line #":")
                           _ (assert (= 2 (count fields)) "Invalid equation")
                           target (bigint (str/trim (first fields)))
                           ns (mapv bigint (str/split (str/trim (second fields)) #"\s+"))
                           _ (assert (and (<= 0 target) (seq ns) (every? #(<= 0 %) ns)) "Invalid equation")]
                     :when (possible? target (reverse ns) part2)] target)))

(assert (= 30 (solve "10: 5 5\n15: 1 5\n20: 2 3 4\n123: 1 2 3\n7: 9 9\n" false)))
(assert (= 168 (solve "10: 5 5\n15: 1 5\n20: 2 3 4\n123: 1 2 3\n7: 9 9\n" true)))
(println (str "Clojure: " (solve (slurp "../input.txt") false)))
