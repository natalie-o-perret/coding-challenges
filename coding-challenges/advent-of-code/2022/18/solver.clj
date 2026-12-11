(require '[clojure.string :as str])
(defn cube-neighbours [p] (map #(mapv + p %) [[1 0 0] [-1 0 0] [0 1 0] [0 -1 0] [0 0 1] [0 0 -1]]))
(defn solve [s part]
  (let [cubes (set (map #(mapv parse-long (str/split % #",")) (str/split-lines (str/trim s))))]
    (if (= part 1) (reduce + (map #(count (remove cubes (cube-neighbours %))) cubes))
        (let [lo (mapv #(dec (apply min (map (fn [p] (p %)) cubes))) (range 3))
              hi (mapv #(inc (apply max (map (fn [p] (p %)) cubes))) (range 3))]
          (loop [queue (conj clojure.lang.PersistentQueue/EMPTY lo) seen #{lo} area 0]
            (if (empty? queue) area
                (let [adjacent (cube-neighbours (peek queue))
                      next (filter #(and (not (cubes %)) (not (seen %)) (every? true? (map <= lo % hi))) adjacent)]
                  (recur (into (pop queue) next) (into seen next) (+ area (count (filter cubes adjacent)))))))))))
