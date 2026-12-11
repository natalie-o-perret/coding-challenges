(ns aoc2021.day05 (:require [aoc2021.util :as u]))
(defn solve [s part]
  (->> (u/lines s)
       (mapcat (fn [line]
                 (when-not (re-matches #"-?\d+,-?\d+ -> -?\d+,-?\d+" line) (u/fail "Invalid vent"))
                 (let [[x y a b] (u/ints line) dx (- a x) dy (- b y)]
                   (when (and (not (zero? dx)) (not (zero? dy)) (not= (abs dx) (abs dy)))
                     (u/fail "Non-45-degree vent"))
                   (when (or (= part 2) (zero? dx) (zero? dy))
                     (for [i (range (inc (max (abs dx) (abs dy))))]
                       [(+ x (* i (compare dx 0))) (+ y (* i (compare dy 0)))])))))
       frequencies vals (filter #(>= % 2)) count))
(defn check []
  (assert (= 1 (solve "0,0 -> 2,0\n1,0 -> 1,2" 1)))
  (assert (= 1 (solve "0,0 -> 2,2\n2,0 -> 0,2" 2))))
