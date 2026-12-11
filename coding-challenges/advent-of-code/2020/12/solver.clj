(ns solver (:require [clojure.string :as str]))
(defn solve [source part]
  (let [lines (str/split-lines (str/trim source))]
    (assert (seq lines))
    (let [[x y] (reduce (fn [[x y dx dy] s]
                          (assert (re-matches #"[NSEWLRF][0-9]+" s))
                          (let [op (first s) n (bigint (subs s 1))]
                            (cond (#{\L \R} op) (do (assert (zero? (mod n 90))) (let [[a b] (nth (iterate (fn [[a b]] [(- b) a]) [dx dy]) (int (mod (* (if (= op \L) 1 -1) (quot n 90)) 4)))] [x y a b]))
                                  (= op \F) [(+ x (* n dx)) (+ y (* n dy)) dx dy]
                                  :else (let [[a b] (case op \N [0N n] \S [0N (- n)] \E [n 0N] \W [(- n) 0N])]
                                          (if (= part 1) [(+ x a) (+ y b) dx dy] [x y (+ dx a) (+ dy b)])))))
                        (if (= part 1) [0N 0N 1N 0N] [0N 0N 10N 1N]) lines)]
      (+ (abs x) (abs y)))))
(assert (= 25N (solve "F10\nN3\nF7\nR90\nF11" 1)))
(assert (= 286N (solve "F10\nN3\nF7\nR90\nF11" 2)))
(assert (= 2N (solve "L450\nF2" 1)))
