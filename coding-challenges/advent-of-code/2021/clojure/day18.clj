(ns aoc2021.day18 (:require [aoc2021.util :as u]))
(defn parse-number [s]
  (let [tokens (vec (re-seq #"\d+|\[|\]|," s))]
    (when-not (= s (apply str tokens)) (u/fail "Invalid snailfish number"))
    (letfn [(node [i depth]
              (let [token (get tokens i)]
                (if (= token "[")
                  (let [[a j] (node (inc i) (inc depth)) _ (when-not (= "," (get tokens j)) (u/fail "Missing comma"))
                        [b k] (node (inc j) (inc depth))]
                    (when-not (= "]" (get tokens k)) (u/fail "Missing bracket")) [(into a b) (inc k)])
                  (if (and token (re-matches #"\d+" token)) [[[(u/number token) depth]] (inc i)] (u/fail "Expected snailfish node")))))]
      (let [[flat end] (node 0 0)] (when-not (= end (count tokens)) (u/fail "Trailing snailfish data")) flat))))
(defn reduced-number [flat]
  (loop [xs flat]
    (if-let [i (first (keep-indexed (fn [i [[_ d] [_ e]]] (when (and (> d 4) (= d e)) i)) (partition 2 1 xs)))]
      (let [[a d] (xs i) [b _] (xs (inc i)) xs (cond-> xs
                                                 (pos? i) (update-in [(dec i) 0] +' a)
                                                 (< (+ i 2) (count xs)) (update-in [(+ i 2) 0] +' b))]
        (recur (vec (concat (subvec xs 0 i) [[0 (dec d)]] (subvec xs (+ i 2))))))
      (if-let [i (first (keep-indexed (fn [i [n _]] (when (>= n 10) i)) xs))]
        (let [[n d] (xs i) a (quot n 2)]
          (recur (vec (concat (subvec xs 0 i) [[a (inc d)] [(- n a) (inc d)]] (subvec xs (inc i)))))) xs))))
(defn add [a b] (reduced-number (mapv (fn [[v d]] [v (inc d)]) (into a b))))
(defn magnitude [flat]
  (loop [xs flat]
    (if (= 1 (count xs)) (ffirst xs)
        (let [depth (apply max (map second xs)) i (first (keep-indexed (fn [i [[_ d] [_ e]]] (when (= depth d e) i)) (partition 2 1 xs)))
              [a d] (xs i) [b _] (xs (inc i))]
          (recur (vec (concat (subvec xs 0 i) [[(+' (*' 3 a) (*' 2 b)) (dec d)]] (subvec xs (+ i 2)))))))))
(defn solve [s part]
  (let [numbers (mapv parse-number (u/lines s))]
    (if (= part 1) (magnitude (reduce add numbers))
        (do (when (< (count numbers) 2) (u/fail "Need two snailfish numbers"))
            (apply max (for [i (range (count numbers)) j (range (count numbers)) :when (not= i j)]
                         (magnitude (add (numbers i) (numbers j)))))))))
(defn check []
  (assert (= 143 (magnitude (parse-number "[[1,2],[[3,4],5]]"))))
  (assert (= (parse-number "[[[[0,9],2],3],4]") (reduced-number (parse-number "[[[[[9,8],1],2],3],4]"))))
  (assert (= 445 (solve "[1,1]\n[2,2]\n[3,3]\n[4,4]" 1))))
