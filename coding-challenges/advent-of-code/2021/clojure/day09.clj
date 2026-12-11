(ns aoc2021.day09 (:require [aoc2021.util :as u]))
(defn solve [s part]
  (let [rows (u/grid s (set "0123456789"))
        heights (into {} (for [y (range (count rows)) x (range (count (first rows)))] [[x y] (- (int (get-in rows [y x])) 48)]))
        lows (filter (fn [p] (every? #(< (heights p) (get heights % 10)) (u/neighbours p))) (keys heights))]
    (if (= part 1) (reduce + (map #(inc (heights %)) lows))
        (let [low-set (set lows)
              owners (reduce (fn [owners [p h]]
                               (let [owner (if (low-set p) p
                                               (let [inherited (set (map owners (filter #(< (get heights % 10) h) (u/neighbours p))))]
                                                 (when-not (= 1 (count inherited)) (u/fail "Missing or ambiguous downhill owner"))
                                                 (first inherited)))]
                                 (assoc owners p owner)))
                             {} (sort-by second (filter #(< (val %) 9) heights)))
              sizes (vals (frequencies (vals owners)))]
          (when (< (count sizes) 3) (u/fail "Fewer than three basins"))
          (reduce *' (take 3 (sort > sizes)))))))
(defn check []
  (assert (= 8 (solve "219\n398\n985" 1)))
  (assert (= 1 (solve "09090" 2)))
  (assert (= 3 (solve "01221012210" 1)))
  (assert (= 45 (solve "01221012210" 2))))
