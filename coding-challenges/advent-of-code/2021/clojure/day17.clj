(ns aoc2021.day17 (:require [aoc2021.util :as u] [clojure.string :as str]))
(defn hits [s]
  (when-not (re-matches #"target area: x=-?\d+\.\.-?\d+, y=-?\d+\.\.-?\d+" (str/trim s)) (u/fail "Invalid target"))
  (let [[xl xh yl yh] (u/ints s)
        _ (when (or (> xl xh) (> yl yh)) (u/fail "Reversed target"))
        vxs (range (min xl 0) (inc (max xh 0)))
        terminal (fn [v] (* (compare v 0) (quot (*' (abs v) (inc (abs v))) 2)))
        tails (some #(<= xl (terminal %) xh) vxs)]
    (when (and tails (<= yl 0 yh)) (u/fail "Infinitely many projectile velocities"))
    ;; For nonzero y, an integer hit time divides 2y.
    (let [limit (if tails (* 2 (max (abs yl) (abs yh))) (apply max (map abs vxs)))]
      (set (for [t (range 1 (inc limit)) vx vxs
                 :let [n (min t (abs vx)) x (* (compare vx 0) (- (* n (abs vx)) (quot (* n (dec n)) 2)))]
                 :when (<= xl x xh)
                 :let [fall (quot (* t (dec t)) 2) low (u/ceil-div (+ yl fall) t) high (u/floor-div (+ yh fall) t)]
                 vy (range low (inc high))] [vx vy])))))
(defn solve [s part]
  (let [velocities (hits s)]
    (if (= part 2) (count velocities)
        (do (when (empty? velocities) (u/fail "No projectile hits"))
            (apply max (map (fn [[_ y]] (if (pos? y) (quot (*' y (inc y)) 2) 0)) velocities))))))
(defn check []
  (assert (= 45 (solve "target area: x=20..30, y=-10..-5" 1)))
  (assert (= 112 (solve "target area: x=-30..-20, y=-10..-5" 2)))
  (assert (= 1 (solve "target area: x=2..2, y=0..0" 2)))
  (assert (= 6 (solve "target area: x=1..1, y=2..3" 1)))
  (assert (try (solve "target area: x=1..1, y=0..0" 2) false (catch clojure.lang.ExceptionInfo _ true))))
