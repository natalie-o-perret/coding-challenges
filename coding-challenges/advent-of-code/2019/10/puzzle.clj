(ns puzzle (:require [clojure.string :as str]))

(defn direction [[ax ay] [bx by]]
  (let [dx (- bx ax) dy (- by ay) g (loop [x (abs dx) y (abs dy)] (if (zero? y) x (recur y (mod x y))))] [(quot dx g) (quot dy g)]))
(defn visible [points a] (count (set (map #(direction a %) (remove #{a} points)))))
(defn clockwise [[ax ay :as a] [bx by :as b]]
  (let [half (fn [[x y]] (if (or (pos? x) (and (zero? x) (neg? y))) 0 1)) cross (- (*' ax by) (*' ay bx))]
    (if (not= (half a) (half b)) (compare (half a) (half b)) (compare 0 cross))))
(defn vaporize [points [sx sy :as base] target]
  (let [groups (group-by #(direction base %) (remove #{base} points))
        dirs (sort clockwise (keys groups))
        rays (into {} (map (fn [[d ps]] [d (sort-by (fn [[x y]] (+ (*' (- x sx) (- x sx)) (*' (- y sy) (- y sy)))) ps)]) groups))]
    (loop [rays rays count 0]
      (when (every? empty? (vals rays)) (throw (ex-info "not enough asteroids" {})))
      (let [[next count answer]
            (reduce (fn [[rs n answer] d]
                      (if (or answer (empty? (rs d))) [rs n answer]
                          (let [[x y] (first (rs d)) n (inc n)] [(update rs d rest) n (when (= n target) (+ (* 100 x) y))]))) [rays count nil] dirs)]
        (if answer answer (recur next count))))))
(defn solve [text part]
  (let [rows (str/split-lines (str/trim text))]
    (when-not (and (seq rows) (seq (first rows)) (every? #(and (= (count %) (count (first rows))) (re-matches #"[.#]+" %)) rows)) (throw (ex-info "invalid map" {})))
    (let [points (vec (for [y (range (count rows)) x (range (count (rows y))) :when (= \# (nth (rows y) x))] [x y])) base (apply max-key #(visible points %) (reverse points))]
      (if (= part 1) (visible points base) (vaporize points base 200)))))
(defn check [] (and (= 8 (solve ".#..#\n.....\n#####\n....#\n...##" 1)) (= 103 (vaporize [[1 1] [1 0] [2 1] [1 2] [0 1] [1 3]] [1 1] 5)) (= 198000000001 (vaporize [[0 0] [2000000000 -1999999999] [1999999999 -1999999998]] [0 0] 1))))
