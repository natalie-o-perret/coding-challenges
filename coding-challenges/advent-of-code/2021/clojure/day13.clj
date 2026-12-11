(ns aoc2021.day13 (:require [aoc2021.util :as u] [clojure.string :as str]))
(defn solve [s part]
  (let [[dots folds & more] (str/split (str/trim s) #"\n\s*\n")
        _ (when (or (nil? folds) (seq more)) (u/fail "Invalid folding input"))
        points (set (map #(do (when-not (re-matches #"\d+,\d+" %) (u/fail "Invalid dot")) (u/ints %)) (u/lines dots)))
        instructions (mapv #(let [[_ axis n] (re-matches #"fold along ([xy])=(\d+)" %)]
                              (when-not axis (u/fail "Invalid fold")) [(if (= axis "x") 0 1) (u/number n)]) (u/lines folds))
        result (reduce (fn [ps [axis n]]
                         (set (map #(update % axis (fn [v] (if (> v n) (- (* 2 n) v) v))) ps)))
                       points (if (= part 1) (take 1 instructions) instructions))]
    (if (= part 1) (count result)
        (let [max-x (apply max (map first result)) max-y (apply max (map second result))]
          (when (some neg? (mapcat identity result)) (u/fail "Fold produces negative coordinates"))
          (str/join "\n" (for [y (range (inc max-y))]
                           (apply str (for [x (range (inc max-x))] (if (result [x y]) \# \.)))))))))
(defn check []
  (assert (= 1 (solve "0,0\n2,0\n\nfold along x=1" 1)))
  (assert (= "#" (solve "0,0\n2,0\n\nfold along x=1" 2))))
