(require '[clojure.string :as str])
(defn solve [s part]
  (let [grid (mapv #(mapv (fn [c] (- (int c) 48)) %) (str/split-lines (str/trim s)))
        h (count grid) w (count (first grid))
        _ (assert (every? #(= w (count %)) grid))
        scores (for [y (range h) x (range w)
                     :let [height (get-in grid [y x])
                           rays (for [[dy dx] [[0 1] [0 -1] [1 0] [-1 0]]]
                                  (map #(get-in grid %) (take-while (fn [[a b]] (and (<= 0 a (dec h)) (<= 0 b (dec w)))) (rest (iterate (fn [[a b]] [(+ a dy) (+ b dx)]) [y x])))))]]
                 (if (= part 1)
                   (if (some #(every? (fn [v] (< v height)) %) rays) 1 0)
                   (reduce * (map #(let [before (count (take-while (fn [v] (< v height)) %))] (+ before (if (< before (count %)) 1 0))) rays))))]
    (if (= part 1) (reduce + scores) (apply max scores))))
