(ns aoc2017.day20 (:require [clojure.string :as str] [clojure.set :as set]))
(defn particles [source]
  (let [pattern #"p=<\s*(-?\d+)\s*,\s*(-?\d+)\s*,\s*(-?\d+)\s*>,\s*v=<\s*(-?\d+)\s*,\s*(-?\d+)\s*,\s*(-?\d+)\s*>,\s*a=<\s*(-?\d+)\s*,\s*(-?\d+)\s*,\s*(-?\d+)\s*>"
        result (mapv (fn [line] (let [m (re-matches pattern (str/trim line))] (assert m "Invalid particle") (mapv bigint (rest m)))) (remove str/blank? (str/split-lines source)))]
    (assert (seq result)) result))
(defn closest [source]
  (let [key (fn [p] (reduce (fn [acc axis]
                              (let [x (p axis) v (p (+ axis 3)) a (p (+ axis 6))
                                    n (cond (not (zero? a)) a (not (zero? v)) v :else x)
                                    s (compare n 0)]
                                (mapv + acc [(* s a) (* s (+ a (* 2 v))) (* s 2 x)]))) [0N 0N 0N] (range 3)))]
    (first (first (sort-by (comp key second) (map-indexed vector (particles source)))))))
(defn isqrt [n]
  (loop [low 0N high (inc n)]
    (if (<= (- high low) 1) low
        (let [mid (quot (+ low high) 2)] (if (<= (* mid mid) n) (recur mid high) (recur low mid))))))
(defn roots [a b c]
  (if (zero? a)
    (if (zero? b) (if (zero? c) nil #{}) (if (and (zero? (rem (- c) b)) (>= (quot (- c) b) 0)) #{(quot (- c) b)} #{}))
    (let [d (- (* b b) (* 4 a c))]
      (if (neg? d) #{}
          (let [r (isqrt d)] (if (not= (* r r) d) #{}
                                 (set (for [n [(- (- b) r) (+ (- b) r)] :when (and (zero? (rem n (* 2 a))) (>= (quot n (* 2 a)) 0))] (quot n (* 2 a))))))))))
(defn survivors [source]
  (let [ps (particles source)
        events (reduce (fn [events [i j]]
                         (let [times (reduce (fn [times axis]
                                               (let [p (- (get-in ps [i axis]) (get-in ps [j axis]))
                                                     v (- (get-in ps [i (+ axis 3)]) (get-in ps [j (+ axis 3)]))
                                                     a (- (get-in ps [i (+ axis 6)]) (get-in ps [j (+ axis 6)]))
                                                     t (roots a (+ a (* 2 v)) (* 2 p))]
                                                 (cond (nil? t) times (nil? times) t :else (set/intersection times t)))) nil (range 3))]
                           (reduce #(update %1 %2 (fnil conj []) [i j]) events (or times #{0})))) (sorted-map) (for [i (range (count ps)) j (range i)] [i j]))]
    (count (reduce (fn [alive [_ pairs]]
                     (let [removed (set (mapcat identity (filter #(every? alive %) pairs)))] (set/difference alive removed))) (set (range (count ps))) events))))
