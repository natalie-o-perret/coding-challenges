(require '[clojure.string :as str])
(defn words [s] (re-seq #"\S+" s))
(defn solve [source part]
  (str (reduce + (for [line (str/split-lines source) :let [row (mapv parse-long (words line))]]
                   (do (assert (and (seq row) (every? pos? row)))
                       (if (= part 1) (- (apply max row) (apply min row))
                           (let [pairs (for [i (range (count row)) j (range (inc i) (count row)) :let [a (max (row i) (row j)) b (min (row i) (row j))] :when (zero? (mod a b))] (quot a b))]
                             (assert (= 1 (count pairs))) (first pairs))))))))
(assert (= "8" (solve "2 4\n3 9" 1)))
(assert (= "18" (solve "5 9 2 8\n9 4 7 3\n3 8 6 5" 1)))
(println "Clojure:" (solve (slurp "../input.txt") 1))
