(ns solver (:require [clojure.string :as str]))
(defn solve [source part]
  (let [[x y peak] (reduce (fn [[x y peak] step]
                             (let [[dx dy] (get {"n" [0 1] "ne" [1 0] "se" [1 -1] "s" [0 -1] "sw" [-1 0] "nw" [-1 1]} step)
                                   _ (assert dx)
                                   x (+ x dx) y (+ y dy)]
                               [x y (max peak (abs x) (abs y) (abs (+ x y)))]))
                           [0 0 0] (str/split (str/trim source) #"," -1))]
    (if (= part 1) (max (abs x) (abs y) (abs (+ x y))) peak)))
