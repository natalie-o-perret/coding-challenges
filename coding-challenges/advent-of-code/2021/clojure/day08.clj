(ns aoc2021.day08 (:require [aoc2021.util :as u] [clojure.string :as str] [clojure.set :as set]))
(defn decode [line part]
  (let [[left right & extra] (str/split line #" \| ")
        parse (fn [s] (mapv #(do (when-not (re-matches #"[a-g]+" %) (u/fail "Invalid display"))
                                 (when-not (= (count %) (count (set %))) (u/fail "Repeated segment")) (set %))
                            (str/split (or s "") #" ")))
        patterns (parse left) output (parse right)]
    (when-not (and (empty? extra) (= 10 (count (set patterns))) (= 4 (count output))) (u/fail "Invalid display"))
    (if (= part 1) (count (filter #{2 3 4 7} (map count output)))
        (let [pick (fn [p] (let [xs (filter p patterns)] (when-not (= 1 (count xs)) (u/fail "Ambiguous display")) (first xs)))
              one (pick #(= 2 (count %))) four (pick #(= 4 (count %)))
              seven (pick #(= 3 (count %))) eight (pick #(= 7 (count %)))
              nine (pick #(and (= 6 (count %)) (set/subset? four %)))
              zero (pick #(and (= 6 (count %)) (not= nine %) (set/subset? one %)))
              six (pick #(and (= 6 (count %)) (not= nine %) (not= zero %)))
              three (pick #(and (= 5 (count %)) (set/subset? one %)))
              five (pick #(and (= 5 (count %)) (set/subset? % six)))
              two (pick #(and (= 5 (count %)) (not= three %) (not= five %)))
              digits (zipmap [zero one two three four five six seven eight nine] (range 10))]
          (reduce #(+ (* 10 %1) (or (digits %2) (u/fail "Unknown digit"))) 0 output)))))
(defn solve [s part] (reduce + (map #(decode % part) (u/lines s))))
(defn check []
  (let [s "acedgfb cdfbe gcdfa fbcad dab cefabd cdfgeb eafb cagedb ab | cdfeb fcadb cdfeb cdbaf"]
    (assert (= 0 (solve s 1))) (assert (= 5353 (solve s 2)))))
