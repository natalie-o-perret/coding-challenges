(ns solver (:require [clojure.string :as str]))
(defn natural [s] (assert (re-matches #"[0-9]+" s)) (bigint s))
(defn gcd [a b] (if (zero? b) a (recur b (mod a b))))
(defn inverse [a m]
  (loop [r a s m x 1N y 0N]
    (if (zero? s) (do (assert (= r 1)) (mod x m)) (let [q (quot r s)] (recur s (- r (* q s)) y (- x (* q y)))))))
(defn solve [source part]
  (let [lines (str/split-lines (str/trim source))]
    (assert (= 2 (count lines)))
    (let [time (natural (first lines)) buses (vec (keep-indexed (fn [i s] (when (not= s "x") (let [n (natural s)] (assert (pos? n)) [i n]))) (str/split (second lines) #"," -1)))]
      (assert (seq buses))
      (if (= part 1) (let [[wait bus] (first (sort (map (fn [[_ b]] [(mod (- time) b) b]) buses)))] (* wait bus))
          (first (reduce (fn [[t period] [offset bus]]
                           (let [g (gcd period bus) delta (- (- offset) t) m (quot bus g)]
                             (assert (zero? (mod delta g)) "Inconsistent schedule")
                             (let [step (if (= m 1) 0N (mod (* (quot delta g) (inverse (quot period g) m)) m)) p (* period m)] [(mod (+ t (* period step)) p) p]))) [0N 1N] buses))))))
(assert (= 295N (solve "939\n7,13,x,x,59,x,31,19" 1)))
(assert (= 1068781N (solve "939\n7,13,x,x,59,x,31,19" 2)))
(assert (= 6N (solve "0\n6,x,8" 2)))
(assert (= 0N (solve "10\n5,7" 1)))
