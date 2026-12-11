(ns aoc2021.day02 (:require [aoc2021.util :as u]))
(defn solve [s part]
  (let [[x depth _]
        (reduce (fn [[x d aim] line]
                  (let [[_ command n] (re-matches #"(forward|up|down) (\d+)" line)
                        _ (when-not command (u/fail "Invalid command")) n (u/number n)]
                    (case command
                      "forward" [(+' x n) (if (= part 2) (+' d (*' aim n)) d) aim]
                      "down" (if (= part 2) [x d (+' aim n)] [x (+' d n) aim])
                      "up" (if (= part 2) [x d (- aim n)] [x (- d n) aim]))))
                [0 0 0] (u/lines s))]
    (*' x depth)))
(defn check []
  (assert (= 12 (solve "down 2\nforward 3\ndown 2" 1)))
  (assert (= 18 (solve "down 2\nforward 3\ndown 2" 2))))
