(ns aoc2021.day14 (:require [aoc2021.util :as u] [clojure.string :as str]))
(defn solve [s steps]
  (let [[template block & more] (str/split (str/trim s) #"\n\s*\n")
        _ (when-not (and (re-matches #"[A-Z]+" template) block (empty? more)) (u/fail "Invalid polymer"))
        rules (into {} (map #(let [[_ a b c] (re-matches #"([A-Z])([A-Z]) -> ([A-Z])" %)]
                               (when-not a (u/fail "Invalid insertion")) [[(first a) (first b)] (first c)]) (u/lines block)))]
    (loop [pairs (frequencies (map vec (partition 2 1 template))) n steps]
      (if (zero? n)
        (let [counts (reduce-kv (fn [m [a _] c] (update m a (fnil +' 0N) c)) {(last template) 1N} pairs)
              values (vals counts)] (- (apply max values) (apply min values)))
        (recur (reduce-kv (fn [m [a b :as pair] count]
                            (if-let [c (rules pair)]
                              (-> m (update [a c] (fnil +' 0N) count) (update [c b] (fnil +' 0N) count))
                              (update m pair (fnil +' 0N) count))) {} pairs) (dec n))))))
(defn check []
  (assert (= 0 (solve "AB\n\nAB -> C" 40)))
  (assert (= 0 (solve "A\n\nAA -> B" 10))))
