(ns solution
  (:require [clojure.string :as str]))

(defn maximum [weights]
  (letfn [(edge [a b] (+ (get-in weights [a b]) (get-in weights [b a])))
          (search [previous remaining]
            (if (empty? remaining)
              (edge previous 0)
              (apply max (map (fn [guest]
                                (+ (edge previous guest)
                                   (search guest (remove #{guest} remaining))))
                              remaining))))]
    (search 0 (range 1 (count weights)))))

(defn solve [source include-self]
  (let [edges (mapv (fn [line]
                      (let [[_ a sign amount b] (re-matches #"([A-Za-z]+) would (gain|lose) ([0-9]+) happiness units by sitting next to ([A-Za-z]+)\." line)]
                        (when (or (nil? a) (= a b))
                          (throw (ex-info "Invalid happiness statement" {:line line})))
                        [[a b] (* (if (= sign "gain") 1 -1) (parse-long amount))]))
                    (remove str/blank? (map str/trim (str/split-lines source))))
        graph (into {} edges)
        guests (vec (sort (set (mapcat first edges))))
        count-guests (count guests)
        size (+ count-guests (if include-self 1 0))]
    (when (or (< count-guests 2) (not= (count edges) (count graph)))
      (throw (ex-info "Expected distinct statements for at least two guests" {})))
    (maximum (mapv (fn [a]
                     (mapv (fn [b]
                             (if (or (= a b) (= a count-guests) (= b count-guests))
                               0
                               (let [value (graph [(guests a) (guests b)])]
                                 (when (nil? value) (throw (ex-info "Missing happiness statement" {})))
                                 value)))
                           (range size)))
                   (range size)))))

(def sample "Alice would gain 54 happiness units by sitting next to Bob.
Alice would lose 79 happiness units by sitting next to Carol.
Alice would lose 2 happiness units by sitting next to David.
Bob would gain 83 happiness units by sitting next to Alice.
Bob would lose 7 happiness units by sitting next to Carol.
Bob would lose 63 happiness units by sitting next to David.
Carol would lose 62 happiness units by sitting next to Alice.
Carol would gain 60 happiness units by sitting next to Bob.
Carol would gain 55 happiness units by sitting next to David.
David would gain 46 happiness units by sitting next to Alice.
David would lose 7 happiness units by sitting next to Bob.
David would gain 41 happiness units by sitting next to Carol.")
(assert (= 330 (solve sample false)))
(assert (= 286 (solve sample true)))
(assert (= -6 (maximum [[0 -1 -1] [-1 0 -1] [-1 -1 0]])))

(println (str "Clojure: " (solve (slurp "../input.txt") false)))
