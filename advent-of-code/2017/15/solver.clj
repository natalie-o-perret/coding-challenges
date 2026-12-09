(ns solver (:require [clojure.string :as str]))
(defn next-value ^long [^long seed ^long factor ^long multiple]
  (loop [value (rem (* seed factor) 2147483647)]
    (if (zero? (rem value multiple)) value
        (recur (rem (* value factor) 2147483647)))))
(defn judge [a b pairs multiple-a multiple-b]
  (let [pairs (long pairs) ma (long multiple-a) mb (long multiple-b)]
    (loop [a (long a) b (long b) i (long 0) matches (long 0)]
      (if (= i pairs) matches
          (let [a (next-value a 16807 ma) b (next-value b 48271 mb)]
            (recur a b (inc i) (if (= (bit-and a 65535) (bit-and b 65535)) (inc matches) matches)))))))
(defn solve [source part]
  (let [lines (str/split-lines (str/trim source))
        _ (assert (= 2 (count lines)))
        seeds (mapv (fn [line name]
                      (let [prefix (str "Generator " name " starts with ")]
                        (assert (str/starts-with? line prefix))
                        (let [n (parse-long (subs line (count prefix)))]
                          (assert (and n (< 0 n 2147483647))) n))) lines ["A" "B"])]
    (if (= part 1) (judge (seeds 0) (seeds 1) 40000000 1 1)
        (judge (seeds 0) (seeds 1) 5000000 4 8))))
