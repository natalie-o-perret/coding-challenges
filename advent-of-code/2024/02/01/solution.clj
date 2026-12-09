(require '[clojure.string :as str])
(defn safe? [row]
  (some (fn [sign] (every? #(<= 1 (*' sign (-' (second %) (first %))) 3) (partition 2 1 row))) [-1 1]))
(defn solve [source part2]
  (count (filter (fn [row] (or (safe? row) (and part2 (some #(safe? (concat (take % row) (drop (inc %) row))) (range (count row))))))
                 (map #(mapv bigint (str/split (str/trim %) #"\s+")) (remove str/blank? (str/split-lines source))))))

(assert (= 2 (solve "1 2 3\n3 2 1\n1 5 6\n1 2 7 3\n1 1\n" false)))
(assert (= 5 (solve "1 2 3\n3 2 1\n1 5 6\n1 2 7 3\n1 1\n" true)))
(println (str "Clojure: " (solve (slurp "../input.txt") false)))
