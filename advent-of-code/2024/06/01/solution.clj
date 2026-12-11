(require '[clojure.string :as str])
(defn grid [s] (let [g (mapv vec (str/split-lines s))] (assert (and (seq g) (seq (first g)) (apply = (map count g))) "Ragged grid") g))
(defn walk [g start block]
  (let [h (count g) w (count (first g)) dirs [[0 -1] [1 0] [0 1] [-1 0]]]
    (loop [[x y :as p] start d 0 seen #{} visited #{}]
      (cond (or (< x 0) (>= x w) (< y 0) (>= y h)) [false visited]
            (seen [x y d]) [true visited]
            :else (let [[dx dy] (dirs d) next [(+ x dx) (+ y dy)]
                        blocked (or (= block next) (= \# (get-in g (vec (reverse next)))))]
                    (recur (if blocked p next) (if blocked (mod (inc d) 4) d) (conj seen [x y d]) (conj visited p)))))))
(defn solve [source part2]
  (let [g (grid source) h (count g) w (count (first g))
        _ (assert (every? #{\. \# \^} (mapcat identity g)) "Invalid cell")
        starts (for [y (range h) x (range w) :when (= \^ (get-in g [y x]))] [x y])
        _ (assert (= 1 (count starts)) "Expected one guard")
        [loops visited] (walk g (first starts) nil)]
    (if (not part2) (count visited)
        (count (for [y (range h) x (range w) :when (= \. (get-in g [y x]))
                     :when (if (visited [x y]) (first (walk g (first starts) [x y])) loops)] 1)))))

(assert (= 8 (solve "......\n.#..#.\n.....#\n.^.#..\n#.....\n...#..\n" false)))
(assert (= 2 (solve "......\n.#..#.\n.....#\n.^.#..\n#.....\n...#..\n" true)))
(println (str "Clojure: " (solve (slurp "../input.txt") false)))
