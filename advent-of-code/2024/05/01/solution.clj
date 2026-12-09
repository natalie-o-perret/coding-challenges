(require '[clojure.string :as str])
(defn solve [source part2]
  (let [sections (str/split (str/trim (str/replace source "\r" "")) #"\n\n")
        _ (assert (= 2 (count sections)) "Expected rules and updates")
        edges (mapv #(mapv bigint (str/split % #"\|")) (str/split-lines (first sections)))
        _ (assert (every? #(= 2 (count %)) edges) "Invalid rule")]
    (reduce +' 0
            (for [line (str/split-lines (second sections))
                  :let [row (mapv bigint (str/split line #","))
                        _ (assert (and (odd? (count row)) (= (count row) (count (set row)))) "Invalid update")
                        pos (zipmap row (range))
                        valid (every? (fn [[a b]] (or (not (contains? pos a)) (not (contains? pos b)) (< (pos a) (pos b)))) edges)]
                  :when (not= valid part2)]
              (if valid (nth row (quot (count row) 2))
                  (loop [pending row ordered []]
                    (if (empty? pending) (nth ordered (quot (count row) 2))
                        (let [v (first (filter (fn [v] (not-any? (fn [[a b]] (and (= b v) (some #{a} pending))) edges)) pending))]
                          (assert (some? v) "Cyclic induced rules")
                          (recur (filterv #(not= v %) pending) (conj ordered v))))))))))

(assert (= 2 (solve "1|2\n2|3\n\n1,2,3\n3,1,2\n2,3,1\n" false)))
(assert (= 4 (solve "1|2\n2|3\n\n1,2,3\n3,1,2\n2,3,1\n" true)))
(println (str "Clojure: " (solve (slurp "../input.txt") false)))
