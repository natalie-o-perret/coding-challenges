(require '[clojure.string :as str])
(defn solve [source part2]
  (second (reduce (fn [[enabled total] [token a b]]
                    (cond (= token "do()") [true total]
                          (= token "don't()") [false total]
                          (or enabled (not part2)) [enabled (+' total (*' (bigint a) (bigint b)))]
                          :else [enabled total]))
                  [true 0] (re-seq #"mul\(([0-9]{1,3}),([0-9]{1,3})\)|do\(\)|don't\(\)" source))))

(assert (= 47 (solve "mul(2,3)don't()mul(5,4)do()mul(3,7)mul(1000,2)" false)))
(assert (= 27 (solve "mul(2,3)don't()mul(5,4)do()mul(3,7)mul(1000,2)" true)))
(println (str "Clojure: " (solve (slurp "../input.txt") false)))
