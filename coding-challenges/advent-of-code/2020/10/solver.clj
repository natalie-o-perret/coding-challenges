(ns solver (:require [clojure.string :as str]))
(defn solve [source part]
  (let [a (vec (sort (map (fn [s] (assert (re-matches #"[0-9]+" s)) (bigint s)) (str/split-lines (str/trim source)))))]
    (assert (and (seq a) (pos? (first a)) (= (count a) (count (set a)))))
    (let [chain (vec (concat [0N] a [(+ 3N (peek a))])) gaps (mapv (fn [[a b]] (- b a)) (partition 2 1 chain))]
      (assert (every? #(<= 1 % 3) gaps) "Disconnected adapters")
      (if (= part 1) (*' (count (filter #{1N} gaps)) (count (filter #{3N} gaps)))
          ((reduce (fn [ways n] (assoc ways n (reduce +' (map #(get ways (- n %) 0N) [1 2 3])))) {0N 1N} (rest chain)) (peek chain))))))
(let [s "16\n10\n15\n5\n1\n11\n7\n19\n6\n12\n4"] (assert (= 35 (solve s 1))) (assert (= 8N (solve s 2))))
(assert (= 1N (solve "3" 2)))
