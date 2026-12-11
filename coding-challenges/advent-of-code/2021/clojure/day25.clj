(ns aoc2021.day25 (:require [aoc2021.util :as u] [clojure.set :as set]))
(defn solve [s]
  (let [rows (u/grid s #{\. \> \v}) h (count rows) w (count (first rows))
        cells (fn [c] (set (for [y (range h) x (range w) :when (= c (get-in rows [y x]))] [x y])))
        east (fn [[x y]] [(mod (inc x) w) y]) south (fn [[x y]] [x (mod (inc y) h)])]
    (loop [e (cells \>) v (cells \v) n 1 seen #{}]
      (when (seen [e v]) (u/fail "Sea cucumbers never settle"))
      (let [occupied (into e v) next-e (set (map #(if (occupied (east %)) % (east %)) e))
            occupied (into next-e v) next-v (set (map #(if (occupied (south %)) % (south %)) v))]
        (if (and (= e next-e) (= v next-v)) n
            (recur next-e next-v (inc n) (conj seen [e v])))))))
(defn check []
  (assert (= 1 (solve ">v")))
  (assert (try (solve ">.") false (catch clojure.lang.ExceptionInfo _ true))))
