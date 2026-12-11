(ns solver (:require [clojure.string :as str]))
(defn solve [source dimensions cycles]
  (assert (and (#{3 4} dimensions) (<= 0 cycles)))
  (let [rows (str/split-lines (str/trim source)) w (count (first rows))]
    (assert (and (pos? w) (every? #(and (= w (count %)) (every? #{\. \#} %)) rows)))
    (let [initial (set (for [y (range (count rows)) x (range w) :when (= \# (get-in rows [y x]))] [x y 0 0]))
          offsets (vec (for [a [-1 0 1] b [-1 0 1] c [-1 0 1] d (if (= dimensions 3) [0] [-1 0 1]) :when (not= [a b c d] [0 0 0 0])] [a b c d]))]
      (loop [active initial cycle 0]
        (if (= cycle cycles) (count active)
            (let [counts (frequencies (for [p active delta offsets] (mapv + p delta)))
                  next (set (keep (fn [[p n]] (when (or (= n 3) (and (= n 2) (active p))) p)) counts))]
              (recur next (inc cycle))))))))
(assert (= 112 (solve ".#.\n..#\n###" 3 6)))
(assert (= 848 (solve ".#.\n..#\n###" 4 6)))
(assert (= 0 (solve "#" 4 6)))
