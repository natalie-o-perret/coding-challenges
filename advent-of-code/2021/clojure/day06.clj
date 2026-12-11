(ns aoc2021.day06 (:require [aoc2021.util :as u] [clojure.string :as str]))
(defn solve [s days]
  (when-not (re-matches #"[0-8](,[0-8])*" (str/trim s)) (u/fail "Invalid fish timers"))
  (loop [counts (reduce #(update %1 (int %2) inc) (vec (repeat 9 0N)) (u/ints s)) days days]
    (if (zero? days) (reduce +' counts)
        (recur (update (conj (subvec counts 1) (first counts)) 6 +' (first counts)) (dec days)))))
(defn check []
  (assert (= 26 (solve "3,4,3,1,2" 18)))
  (assert (= 26984457539 (solve "3,4,3,1,2" 256))))
