(require '[clojure.string :as str])
(defn grid [s] (let [g (mapv vec (str/split-lines s))] (assert (and (seq g) (seq (first g)) (apply = (map count g))) "Ragged grid") g))
(defn solve [source part2]
  (let [g (grid source) h (count g) w (count (first g))
        groups (vals (group-by #(get-in g (vec (reverse %))) (for [y (range h) x (range w) :when (not= \. (get-in g [y x]))] [x y])))
        inside? (fn [[x y]] (and (<= 0 x) (< x w) (<= 0 y) (< y h)))]
    (count (set (mapcat identity
                        (for [points groups [ax ay :as a] points [bx by :as b] points :when (not= a b)
                              :let [dx (- bx ax) dy (- by ay)
                                    divisor (if part2 (loop [a (abs dx) b (abs dy)] (if (zero? b) a (recur b (mod a b)))) 1)
                                    dx (quot dx divisor) dy (quot dy divisor)
                                    next (fn [[x y]] [(- x dx) (- y dy)])]]
                          (if part2 (take-while inside? (iterate next a)) (filter inside? [(next a)]))))))))

(assert (= 2 (solve "A....\n.....\n..A..\n.....\n....A\n" false)))
(assert (= 5 (solve "A....\n.....\n..A..\n.....\n....A\n" true)))
(println (str "Clojure: " (solve (slurp "../input.txt") false)))
