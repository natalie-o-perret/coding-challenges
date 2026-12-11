(ns aoc2021.day15 (:require [aoc2021.util :as u]))
(defn solve [s tiles]
  (let [rows (u/grid s (set "123456789")) h (count rows) w (count (first rows))
        width (* w tiles) height (* h tiles)
        risk (fn [[x y]] (inc (mod (+ (- (int (get-in rows [(mod y h) (mod x w)])) 49) (quot x w) (quot y h)) 9)))]
    (u/dijkstra [0 0] #(= % [(dec width) (dec height)])
                (fn [p] (for [[x y :as q] (u/neighbours p) :when (and (<= 0 x) (< x width) (<= 0 y) (< y height))]
                          [q (risk q)])))))
(defn check []
  (assert (= 6 (solve "12\n34" 1)))
  (assert (= 0 (solve "8" 1))))
