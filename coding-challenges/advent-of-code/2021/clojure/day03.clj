(ns aoc2021.day03 (:require [aoc2021.util :as u]))
(defn binary [bits] (reduce #(+' (*' 2 %1) (if (= %2 \1) 1 0)) 0 bits))
(defn rating [rows oxygen]
  (loop [rows rows i 0]
    (if (or (= 1 (count rows)) (= i (count (first rows)))) (binary (first rows))
        (let [ones (count (filter #(= \1 (nth % i)) rows)) zeros (- (count rows) ones)
              bit (cond (zero? ones) \0 (zero? zeros) \1
                        oxygen (if (>= ones zeros) \1 \0)
                        :else (if (<= zeros ones) \0 \1))]
          (recur (filterv #(= bit (nth % i)) rows) (inc i))))))
(defn solve [s part]
  (let [rows (u/grid s #{\0 \1})]
    (if (= part 2) (*' (rating rows true) (rating rows false))
        (let [bits (map #(if (>= (* 2 (count (filter #{\1} %))) (count rows)) \1 \0)
                        (apply map vector rows))]
          (*' (binary bits) (binary (map #(if (= % \1) \0 \1) bits)))))))
(defn check []
  (assert (= 0 (solve "01\n11\n10" 1)))
  (assert (= 3 (solve "01\n11\n10" 2)))
  (assert (= 9 (solve "11\n11" 2))))
