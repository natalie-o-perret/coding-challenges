(load-file "../../intcode.clj")
(ns aoc2019.day11 (:require [clojure.string :as str] [aoc2019.intcode :as ic]))
(defn paint [program initial]
  (loop [vm (ic/machine program) panels {[0 0] initial} painted #{} p [0 0] d 0 pending nil]
    (let [[vm event value] (ic/run vm)]
      (case event
        :halted (do (assert (nil? pending) "Incomplete paint pair") [panels painted])
        :blocked (do (assert (nil? pending) "Input during paint pair") (recur (ic/enqueue vm [(get panels p 0)]) panels painted p d pending))
        :running (recur vm panels painted p d pending)
        :output (do (assert (#{0 1} value) "Invalid paint or turn")
                    (if (nil? pending) (recur vm panels painted p d value)
                        (let [d (mod (+ d (if (= value 1) 1 3)) 4)]
                          (recur vm (assoc panels p pending) (conj painted p) (mapv + p (nth [[0 -1] [1 0] [0 1] [-1 0]] d)) d nil))))))))
(defn render [panels]
  (let [white (set (for [[p colour] panels :when (= colour 1)] p))]
    (if (empty? white) ""
        (str/join "\n" (for [y (range (apply min (map second white)) (inc (apply max (map second white))))]
                         (str/trimr (apply str (for [x (range (apply min (map first white)) (inc (apply max (map first white))))] (if (white [x y]) \# \space)))))))))
(defn solve [text part] (let [[panels painted] (paint (ic/parse text) (if (= part 2) 1 0))] (if (= part 1) (count painted) (render panels))))
(defn self-test []
  (let [[panels painted] (paint [3 100 104 1 104 1 3 100 104 1 104 0 99] 0)]
    (assert (= 2 (count painted))) (assert (= "##" (render panels)))
    (assert (= "" (render (first (paint [104 0 104 0 99] 1)))))
    (assert (empty? (second (paint [99] 1))))))
