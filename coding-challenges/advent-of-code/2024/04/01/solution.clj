(require '[clojure.string :as str])
(defn grid [s] (let [g (mapv vec (str/split-lines s))] (assert (and (seq g) (seq (first g)) (apply = (map count g))) "Ragged grid") g))
(defn solve [source part2]
  (let [g (grid source) h (count g) w (count (first g))
        at (fn [x y] (get-in g [y x] \.))
        pair? (fn [a b] (= #{\M \S} (set [a b])))]
    (count (for [y (range h) x (range w) [dx dy] (if part2 [[0 0]] (for [dy [-1 0 1] dx [-1 0 1] :when (not= [dx dy] [0 0])] [dx dy]))
                 :when (if part2
                         (and (= \A (at x y)) (pair? (at (dec x) (dec y)) (at (inc x) (inc y))) (pair? (at (inc x) (dec y)) (at (dec x) (inc y))))
                         (every? #(= (nth "XMAS" %) (at (+ x (* % dx)) (+ y (* % dy)))) (range 4)))] 1))))

(assert (= 3 (solve "XMAS...\nMM.....\nA.A....\nS..S...\n....M.S\n.....A.\n....M.S\n" false)))
(assert (= 1 (solve "XMAS...\nMM.....\nA.A....\nS..S...\n....M.S\n.....A.\n....M.S\n" true)))
(println (str "Clojure: " (solve (slurp "../input.txt") false)))
