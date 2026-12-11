(require '[clojure.string :as str])
(defn solve [source part2]
  (let [rows (mapv #(mapv bigint (str/split (str/trim %) #"\s+")) (remove str/blank? (str/split-lines source)))
        _ (assert (every? #(= 2 (count %)) rows) "Expected two columns")
        a (sort (map first rows)) b (sort (map second rows)) counts (frequencies b)]
    (reduce +' 0 (if part2 (map #(*' % (get counts % 0)) a) (map #(abs (-' %1 %2)) a b)))))

(assert (= 2 (solve "1 3\n2 2\n3 3\n" false)))
(assert (= 8 (solve "1 3\n2 2\n3 3\n" true)))
(println (str "Clojure: " (solve (slurp "../input.txt") false)))
