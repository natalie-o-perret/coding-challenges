(ns aoc2021.day21 (:require [aoc2021.util :as u]))
(defn positions [s]
  (let [ls (u/lines s)]
    (when-not (and (= 2 (count ls)) (re-matches #"Player 1 starting position: (10|[1-9])" (ls 0))
                   (re-matches #"Player 2 starting position: (10|[1-9])" (ls 1))) (u/fail "Invalid player positions"))
    (mapv #(second (u/ints %)) ls)))
(defn deterministic [[a b]]
  (loop [a a b b sa 0 sb 0 rolls 0]
    (let [move (reduce + (map #(inc (mod % 100)) (range rolls (+ rolls 3))))
          a (inc (mod (+ (dec a) move) 10)) sa (+ sa a)]
      (if (>= sa 1000) (*' sb (+ rolls 3)) (recur b a sb sa (+ rolls 3))))))
(def quantum-rolls (frequencies (for [a [1 2 3] b [1 2 3] c [1 2 3]] (+ a b c))))
(defn quantum [[a b]]
  (let [cache (atom {})]
    (letfn [(wins [a b sa sb]
              (if (>= sb 21) [0N 1N]
                  (if-let [answer (@cache [a b sa sb])] answer
                          (let [answer (reduce (fn [[wa wb] [move multiplicity]]
                                                 (let [next (inc (mod (+ (dec a) move) 10))
                                                       [other own] (wins b next sb (+ sa next))]
                                                   [(+' wa (*' own multiplicity)) (+' wb (*' other multiplicity))])) [0N 0N] quantum-rolls)]
                            (swap! cache assoc [a b sa sb] answer) answer))))]
      (apply max (wins a b 0 0)))))
(defn solve [s part] ((if (= part 1) deterministic quantum) (positions s)))
(defn check []
  (assert (= 739785 (deterministic [4 8])))
  (assert (= 444356092776315 (quantum [4 8]))))
