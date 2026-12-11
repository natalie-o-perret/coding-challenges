(ns sky (:require [clojure.string :as s]))

(defn parse [text]
  (mapv (fn [line]
          (let [m (re-matches #"position=<\s*(-?\d+),\s*(-?\d+)>\s+velocity=<\s*(-?\d+),\s*(-?\d+)>" (s/trim line))]
            (assert m "Invalid point")
            (mapv bigint (rest m)))) (s/split-lines (s/trim text))))

(defn bounds [points t]
  (let [xs (map #(+ (nth % 0) (* (nth % 2) t)) points)
        ys (map #(+ (nth % 1) (* (nth % 3) t)) points)]
    [(apply min xs) (apply max xs) (apply min ys) (apply max ys)]))

(defn area [points t]
  (let [[x0 x1 y0 y1] (bounds points t)] (* (inc (- x1 x0)) (inc (- y1 y0)))))

(defn floor-div [a b]
  (let [q (quot a b) r (rem a b)] (if (and (not (zero? r)) (not= (neg? r) (neg? b))) (dec q) q)))

(defn alignment [points]
  (let [cuts (sort (into #{0N} (mapcat (fn [[p q axis]]
                                         (let [dv (- (nth p (+ axis 2)) (nth q (+ axis 2)))]
                                           (if (zero? dv) [] (let [t (floor-div (- (nth q axis) (nth p axis)) dv)] (if (neg? t) [] [t (inc t)])))))
                                       (for [p points q points axis [0 1]] [p q axis]))))
        candidates (into (set cuts) (mapcat (fn [[lo hi]]
                                              (if (<= (- hi lo) 2) []
                                                  (let [a0 (area points lo) a1 (area points (inc lo)) a2 (area points (+ lo 2))
                                                        a (quot (+ a2 (- (* 2 a1)) a0) 2) b (- a1 a0 a)]
                                                    (if (pos? a) (let [v (floor-div (- b) (* 2 a))] (map #(max lo (min hi (+ lo %))) [v (inc v)])) [])))) (partition 2 1 cuts)))]
    (first (sort-by (fn [t] [(area points t) t]) candidates))))

(defn render [points t]
  (let [[x0 x1 y0 y1] (bounds points t)
        occupied (set (map (fn [[x y vx vy]] [(+ x (* vx t)) (+ y (* vy t))]) points))]
    (s/join "\n" (for [y (range y0 (inc y1))] (apply str (for [x (range x0 (inc x1))] (if (occupied [x y]) \# \.)))))))

(defn checks []
  (assert (= 20 (alignment [[0N 0N 0N 0N] [4N 40N -1N -2N]])))
  (assert (= 1000000000 (alignment [[0N 0N 1N 0N] [2000000000N 0N -1N 0N]])))
  (assert (= 0 (alignment [[0N 0N 0N 0N] [2N 2N 0N 0N]])))
  (assert (= "#" (render [[0N 0N 1N 0N] [4N 0N -1N 0N]] 2))))
