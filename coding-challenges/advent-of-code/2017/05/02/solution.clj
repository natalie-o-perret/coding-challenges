(require '[clojure.string :as str])
(defn words [s] (re-seq #"\S+" s))
(defn solve [source part]
  (loop [jumps (mapv parse-long (words source)) position 0 steps 0]
    (if (or (neg? position) (>= position (count jumps))) (str steps)
        (let [offset (jumps position)] (recur (update jumps position + (if (and (= part 2) (>= offset 3)) -1 1)) (+ position offset) (inc steps))))))
(assert (= "1" (solve "-1" 2)))
(assert (= "10" (solve "0\n3\n0\n1\n-3" 2)))
(println "Clojure:" (solve (slurp "../input.txt") 2))
