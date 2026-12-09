(ns aoc2017.day22 (:require [clojure.string :as str]))
(defn infect [source bursts evolved]
  (let [rows (str/split-lines source) n (count rows) center (quot n 2)
        _ (assert (and (odd? n) (every? #(and (= n (count %)) (every? #{\. \#} %)) rows)))
        nodes (java.util.HashMap.)]
    (doseq [y (range n) x (range n) :when (= \# (get-in rows [y x]))] (.put nodes [(- x center) (- y center)] 2))
    (loop [i 0 x 0 y 0 direction 0 answer 0]
      (if (= i bursts) answer
          (let [key [x y] state (long (.getOrDefault nodes key 0))
                d (mod (+ direction (if evolved (dec state) (if (= state 2) 1 -1))) 4)
                next-state (mod (+ state (if evolved 1 2)) 4)
                [dx dy] (nth [[0 -1] [1 0] [0 1] [-1 0]] d)]
            (if (zero? next-state) (.remove nodes key) (.put nodes key next-state))
            (recur (inc i) (+ x dx) (+ y dy) d (if (= next-state 2) (inc answer) answer)))))))
