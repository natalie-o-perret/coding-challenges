(ns aoc2021.day10 (:require [aoc2021.util :as u]))
(def pairs {\( \) \[ \] \{ \} \< \>})
(defn scan [line]
  (loop [chars (seq line) stack []]
    (if-let [c (first chars)]
      (cond (pairs c) (recur (next chars) (conj stack (pairs c)))
            (not (#{\) \] \} \>} c)) (u/fail "Invalid bracket")
            (= c (peek stack)) (recur (next chars) (pop stack))
            :else [c []])
      [nil (reverse stack)])))
(defn solve [s part]
  (let [results (map scan (u/lines s))]
    (if (= part 1) (reduce + (map #(get {\) 3 \] 57 \} 1197 \> 25137} (first %) 0) results))
        (let [scores (sort (for [[bad stack] results :when (and (nil? bad) (seq stack))]
                             (reduce #(+ (*' 5 %1) ({\) 1 \] 2 \} 3 \> 4} %2)) 0 stack)))]
          (when (or (empty? scores) (even? (count scores))) (u/fail "No unique completion median"))
          (nth (vec scores) (quot (count scores) 2))))))
(defn check []
  (assert (= 57 (solve "(]" 1)))
  (assert (= 11 (solve "([" 2))))
