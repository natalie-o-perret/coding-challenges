(ns aoc2021.day16 (:require [aoc2021.util :as u] [clojure.string :as str]))
(defn read-bits [bits index n]
  (when (> (+ index n) (count bits)) (u/fail "Truncated packet"))
  [(reduce #(+ (*' 2 %1) %2) 0 (subvec bits index (+ index n))) (+ index n)])
(declare packet)
(defn packet [bits index]
  (let [[version i] (read-bits bits index 3) [kind i] (read-bits bits i 3)]
    (if (= kind 4)
      (loop [i i value 0N]
        (let [[flag j] (read-bits bits i 1) [chunk k] (read-bits bits j 4) value (+ (*' value 16) chunk)]
          (if (zero? flag) [version value k] (recur k value))))
      (let [[mode i] (read-bits bits i 1)
            [children end]
            (if (zero? mode)
              (let [[size i] (read-bits bits i 15) limit (+ i size)]
                (when (> limit (count bits)) (u/fail "Operator exceeds input"))
                (loop [i i children []]
                  (cond (= i limit) [children i]
                        (> i limit) (u/fail "Operator bit length mismatch")
                        :else (let [[v n j] (packet bits i)] (recur j (conj children [v n]))))))
              (let [[size i] (read-bits bits i 11)]
                (loop [n size i i children []]
                  (if (zero? n) [children i]
                      (let [[v value j] (packet bits i)] (recur (dec n) j (conj children [v value])))))))
            values (mapv second children) arity (count values)]
        (when (or (zero? arity) (and (#{5 6 7} kind) (not= arity 2))) (u/fail "Invalid operator arity"))
        [(reduce +' version (map first children))
         (case (int kind)
           0 (reduce +' values) 1 (reduce *' values) 2 (apply min values) 3 (apply max values)
           5 (if (> (values 0) (values 1)) 1 0) 6 (if (< (values 0) (values 1)) 1 0)
           7 (if (= (values 0) (values 1)) 1 0)) end]))))
(defn solve [s part]
  (let [s (str/trim s)]
    (when-not (re-matches #"[0-9A-Fa-f]+" s) (u/fail "Invalid hexadecimal packet"))
    (let [bits (vec (mapcat #(let [v (Character/digit ^char % 16)] (map (fn [shift] (bit-and 1 (bit-shift-right v shift))) [3 2 1 0])) s))
          [versions value end] (packet bits 0)]
      (when-not (every? zero? (subvec bits end)) (u/fail "Nonzero trailing packet data"))
      (if (= part 1) versions value))))
(defn check []
  (assert (= 16 (solve "8A004A801A8002F478" 1)))
  (assert (= 1 (solve "9C0141080250320F1802104A08" 2)))
  (assert (try (solve "D2FE2F" 2) false (catch clojure.lang.ExceptionInfo _ true))))
