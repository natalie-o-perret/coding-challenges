(ns solver (:require [clojure.string :as str]))
(defn solve [source part preamble]
  (let [a (mapv (fn [s] (assert (re-matches #"[0-9]+" s)) (let [n (bigint s)] (assert (pos? n)) n)) (str/split-lines (str/trim source)))]
    (assert (and (>= preamble 2) (> (count a) preamble)))
    (let [invalid (some (fn [i] (when-not (some true? (for [j (range (- i preamble) i) k (range (inc j) i)] (= (+ (a j) (a k)) (a i)))) (a i))) (range preamble (count a)))]
      (assert invalid "No invalid number")
      (if (= part 1) invalid
          (or (some (fn [start]
                      (loop [end start total 0N]
                        (when (< end (count a))
                          (let [total (+ total (a end))]
                            (cond (and (= total invalid) (> end start)) (let [span (subvec a start (inc end))] (+ (apply min span) (apply max span)))
                                  (>= total invalid) nil
                                  :else (recur (inc end) total)))))) (range (count a)))
              (throw (ex-info "No contiguous range" {})))))))
(let [s "35\n20\n15\n25\n47\n40\n62\n55\n65\n95\n102\n117\n150\n182\n127\n219\n299\n277\n309\n576"]
  (assert (= 127N (solve s 1 5))) (assert (= 62N (solve s 2 5))))
(assert (= 10N (solve "1\n2\n3\n4\n5\n10" 1 5)))
