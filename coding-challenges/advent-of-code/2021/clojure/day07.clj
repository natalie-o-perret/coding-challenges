(ns aoc2021.day07 (:require [aoc2021.util :as u] [clojure.string :as str]))
(defn solve [s part]
  (when-not (re-matches #"-?\d+(,-?\d+)*" (str/trim s)) (u/fail "Invalid positions"))
  (let [xs (sort (u/ints s)) cost (fn [p] (reduce +' (map #(let [d (abs (- % p))]
                                                             (if (= part 1) d (quot (*' d (inc d)) 2))) xs)))]
    (if (= part 1) (cost (nth (vec xs) (quot (count xs) 2)))
        (let [mean (u/floor-div (reduce +' xs) (count xs))]
          (min (cost mean) (cost (inc mean)))))))
(defn check []
  (assert (= 37 (solve "16,1,2,0,4,2,7,1,2,14" 1)))
  (assert (= 168 (solve "16,1,2,0,4,2,7,1,2,14" 2))))
