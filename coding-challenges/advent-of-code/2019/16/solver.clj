(ns aoc2019.day16 (:require [clojure.string :as str]))
(defn parse [text]
  (let [s (str/trim text)] (assert (re-matches #"[0-9]+" s) "Invalid signal") (mapv #(- (int %) 48) s)))
(defn phase [values offset size]
  (if (>= offset (quot size 2))
    (vec (reverse (rest (reductions #(mod (+ %1 %2) 10) 0 (rseq values)))))
    (let [prefix (vec (reductions + 0 values))]
      (mapv (fn [i]
              (let [step (inc i)
                    total (reduce (fn [sum start]
                                    (let [sum (+ sum (- (prefix (- (min size (+ start step)) offset)) (prefix (- start offset))))
                                          negative (+ start (* 2 step))]
                                      (if (< negative size)
                                        (- sum (- (prefix (- (min size (+ negative step)) offset)) (prefix (- negative offset))))
                                        sum)))
                                  0 (range i size (* 4 step)))]
                (mod (abs total) 10))) (range offset size)))))
(defn transform [digits repeats phases offset width]
  (let [size (* (count digits) repeats)]
    (assert (and (pos? repeats) (not (neg? phases)) (<= 0 offset) (<= (+ offset width) size)))
    (let [values (mapv #(digits (mod % (count digits))) (range offset size))]
      (apply str (take width (nth (iterate #(phase % offset size) values) phases))))))
(defn solve [text part]
  (let [p (parse text)]
    (if (= part 1) (transform p 1 100 0 8)
        (do (assert (>= (count p) 7)) (transform p 10000 100 (reduce #(+ (* %1 10) %2) 0 (take 7 p)) 8)))))
(defn self-test []
  (let [p (parse "12345678")]
    (assert (= "01029498" (transform p 1 4 0 8)))
    (assert (= "6158" (transform p 1 1 4 4)))
    (assert (= "1029498" (transform p 1 4 1 7)))))
