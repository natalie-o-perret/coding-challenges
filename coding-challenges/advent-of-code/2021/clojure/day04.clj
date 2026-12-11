(ns aoc2021.day04 (:require [aoc2021.util :as u] [clojure.string :as str]))
(defn solve [s part]
  (let [[draw & blocks] (str/split (str/trim s) #"\n\s*\n")
        _ (when-not (re-matches #"\d+(,\d+)*" draw) (u/fail "Invalid draws"))
        draws (u/ints draw)
        boards (mapv #(mapv (fn [line]
                              (when-not (re-matches #"\s*\d+(\s+\d+){4}\s*" line) (u/fail "Invalid board row"))
                              (u/ints line)) (u/lines %)) blocks)]
    (when-not (and (seq boards) (every? #(and (= 5 (count %)) (every? (fn [r] (= 5 (count r))) %)) boards))
      (u/fail "Invalid bingo boards"))
    (loop [remaining draws marked #{} boards boards last-score nil]
      (if-let [n (first remaining)]
        (let [marked (conj marked n)
              [won live] ((juxt filter remove)
                          #(some (fn [row] (every? marked row)) (concat % (apply map vector %))) boards)
              score (when (seq won) (*' n (reduce +' 0 (remove marked (mapcat identity (last won))))))]
          (if (and (= part 1) (seq won))
            (*' n (reduce +' 0 (remove marked (mapcat identity (first won)))))
            (if (empty? live) score (recur (rest remaining) marked (vec live) (or score last-score)))))
        (u/fail "Not all boards won")))))
(defn check []
  (let [s "1,2,3,4,5\n\n1 2 3 4 5\n6 7 8 9 10\n11 12 13 14 15\n16 17 18 19 20\n21 22 23 24 25"]
    (assert (= 1550 (solve s 1))) (assert (= 1550 (solve s 2)))))
