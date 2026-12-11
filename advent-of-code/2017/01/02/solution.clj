(require '[clojure.string :as str])
(defn words [s] (re-seq #"\S+" s))
(defn solve [source part]
  (let [s (str/trim source) n (count s) step (if (= part 1) 1 (quot n 2))]
    (assert (and (pos? n) (every? #(<= (int \0) (int %) (int \9)) s) (or (= part 1) (even? n))))
    (str (reduce + (for [i (range n) :when (= (nth s i) (nth s (mod (+ i step) n)))] (- (int (nth s i)) (int \0)))))))
(assert (= "6" (solve "1212" 2)))
(assert (= "4" (solve "1111" 2)))
(assert (= "0" (solve "1122" 2)))
(println "Clojure:" (solve (slurp "../input.txt") 2))
