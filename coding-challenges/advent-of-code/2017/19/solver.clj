(ns aoc2017.day19 (:require [clojure.string :as str]))
(defn trace [source]
  (let [grid (str/split-lines source)
        entrances (keep-indexed #(when (= %2 \|) %1) (first grid))
        at (fn [x y] (get (get grid y "") x \space))]
    (assert (= 1 (count entrances)))
    (loop [x (first entrances) y 0 dx 0 dy 1 steps 0 letters "" seen #{}]
      (let [cell (at x y) state [x y dx dy]]
        (if (= cell \space) [letters steps]
            (do
              (assert (not (seen state)) "Cyclic path")
              (assert (or (Character/isLetter cell) (#{\| \- \+} cell)))
              (let [turns (when (= cell \+) (filter (fn [[a b]] (not= \space (at (+ x a) (+ y b)))) [[dy dx] [(- dy) (- dx)]]))
                    _ (when turns (assert (= 1 (count turns)) "Ambiguous junction"))
                    [a b] (if turns (first turns) [dx dy])]
                (recur (+ x a) (+ y b) a b (inc steps) (if (Character/isLetter cell) (str letters cell) letters) (conj seen state)))))))))
