(ns aoc2021.day01 (:require [aoc2021.util :as u]))
(defn solve [s window]
  (let [xs (mapv u/number (u/lines s))]
    (count (filter true? (map < xs (drop window xs))))))
(defn check []
  (assert (= 2 (solve "1\n2\n1\n4" 1)))
  (assert (= 1 (solve "1\n2\n1\n4" 3))))
