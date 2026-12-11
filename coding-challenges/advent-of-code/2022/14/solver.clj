(require '[clojure.string :as str])
(defn solve [s part]
  (let [rocks (set (mapcat (fn [line]
                             (mapcat (fn [[[x y] [a b]]]
                                       (assert (or (= x a) (= y b)))
                                       (for [i (range (min x a) (inc (max x a))) j (range (min y b) (inc (max y b)))] [i j]))
                                     (partition 2 1 (mapv #(mapv parse-long (str/split % #",")) (str/split line #" -> "))))) (str/split-lines (str/trim s))))
        bottom (apply max (map second rocks)) floor (+ bottom 2)]
    (loop [occupied rocks total 0]
      (if (occupied [500 0]) total
          (let [resting (loop [[x y :as p] [500 0]]
                          (if (and (= part 1) (> y bottom)) nil
                              (if-let [q (first (remove #(or (occupied %) (and (= part 2) (= (second %) floor))) [[x (inc y)] [(dec x) (inc y)] [(inc x) (inc y)]]))]
                                (recur q) p)))]
            (if (nil? resting) total (recur (conj occupied resting) (inc total))))))))
