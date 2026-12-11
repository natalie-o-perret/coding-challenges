(ns aoc2021.day11 (:require [aoc2021.util :as u]))
(defn step [grid]
  (loop [g (update-vals grid inc) flashed #{}]
    (if-let [p (first (for [[p e] g :when (and (> e 9) (not (flashed p)))] p))]
      (recur (reduce #(if (contains? %1 %2) (update %1 %2 inc) %1) g
                     (for [dx [-1 0 1] dy [-1 0 1] :when (not= [dx dy] [0 0])] (mapv + p [dx dy])))
             (conj flashed p))
      [(reduce #(assoc %1 %2 0) g flashed) (count flashed)])))
(defn solve [s part]
  (let [rows (u/grid s (set "0123456789"))
        grid (into {} (for [y (range (count rows)) x (range (count (first rows)))] [[x y] (- (int (get-in rows [y x])) 48)]))]
    (loop [g grid n 0 total 0 seen #{}]
      (if (and (= part 1) (= n 100)) total
          (do (when (and (= part 2) (seen g)) (u/fail "Energy cycle never synchronises"))
              (let [[next flashes] (step g)]
                (if (and (= part 2) (= flashes (count g))) (inc n)
                    (recur next (inc n) (+ total flashes) (conj seen g)))))))))
(defn check []
  (assert (= 10 (solve "0" 1)))
  (assert (= 10 (solve "0" 2))))
