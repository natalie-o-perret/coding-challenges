(ns aoc2021.util
  (:refer-clojure :exclude [ints])
  (:require [clojure.string :as str]))

(defn fail [message] (throw (ex-info message {})))
(defn number [s]
  (when-not (re-matches #"-?\d+" s) (fail "Invalid integer"))
  (bigint s))
(defn ints [s] (mapv number (re-seq #"-?\d+" s)))
(defn lines [s] (vec (str/split-lines (str/trim s))))
(defn grid [s allowed]
  (let [rows (mapv vec (lines s)) w (count (first rows))]
    (when-not (and (pos? w) (every? #(= w (count %)) rows)
                   (every? allowed (mapcat identity rows)))
      (fail "Invalid rectangular grid"))
    rows))
(defn neighbours [[x y]] [[(inc x) y] [(dec x) y] [x (inc y)] [x (dec y)]])
(defn floor-div [a b] (let [q (quot a b)] (if (neg? (rem a b)) (dec q) q)))
(defn ceil-div [a b] (- (floor-div (- a) b)))
(defn dijkstra [start goal neighbours]
  (let [queue (java.util.PriorityQueue. 11
                                        (reify java.util.Comparator
                                          (compare [_ a b] (compare (first a) (first b)))))]
    (.add queue [0 start])
    (loop [dist {start 0}]
      (when (.isEmpty queue) (fail "No path"))
      (let [[cost state] (.poll queue)]
        (cond
          (not= cost (get dist state)) (recur dist)
          (goal state) cost
          :else
          (recur (reduce (fn [d [next weight]]
                           (let [candidate (+' cost weight)]
                             (if (or (not (contains? d next)) (< candidate (d next)))
                               (do (.add queue [candidate next]) (assoc d next candidate)) d)))
                         dist (neighbours state))))))))
