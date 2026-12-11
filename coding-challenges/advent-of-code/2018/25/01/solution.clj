(require '[clojure.string :as str])

(defn solve [source]
  (let [points (mapv (fn [line]
                       (let [p (mapv #(bigint (str/trim %)) (str/split line #","))]
                         (assert (= 4 (count p))) p))
                     (remove str/blank? (str/split-lines source)))
        parent (atom (vec (range (count points))))]
    (letfn [(root [i] (if (= i (@parent i)) i (recur (@parent i))))]
      (doseq [i (range (count points)) j (range i)
              :when (<= (reduce + (map #(abs (- %1 %2)) (points i) (points j))) 3)]
        (swap! parent assoc (root i) (root j)))
      (count (set (map root (range (count points))))))))

(assert (= 2 (solve "0,0,0,0\n0,0,0,0\n3,0,0,0\n6,0,0,0\n10,0,0,0")))
(assert (= 0 (solve "")))
(println (str "Clojure: " (solve (slurp "../input.txt"))))
