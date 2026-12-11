(ns solver (:require [clojure.string :as str] [clojure.set :as set]))
(defn natural [s] (assert (re-matches #"[0-9]+" s)) (bigint s))
(defn solve [source part]
  (let [sections (str/split (str/replace (str/trim source) "\r\n" "\n") #"\n\n")]
    (assert (= 3 (count sections)))
    (let [rules (mapv (fn [line] (let [[_ name a b c d] (re-matches #"([a-z ]+): ([0-9]+)-([0-9]+) or ([0-9]+)-([0-9]+)" line)]
                                   (assert name) (let [[a b c d] (mapv natural [a b c d])] (assert (and (<= a b) (<= c d))) [name a b c d]))) (str/split-lines (sections 0)))
          _ (assert (= (count rules) (count (set (map first rules)))))
          ticket (fn [s] (let [t (mapv natural (str/split s #"," -1))] (assert (= (count t) (count rules))) t))
          own (str/split-lines (sections 1)) nearby (str/split-lines (sections 2))
          _ (assert (and (= 2 (count own)) (= "your ticket:" (first own)) (= "nearby tickets:" (first nearby))))
          mine (ticket (second own)) tickets (mapv ticket (rest nearby))
          accepts (fn [[_ a b c d] n] (or (<= a n b) (<= c n d)))
          valid-number (fn [n] (some #(accepts % n) rules))]
      (if (= part 1) (reduce +' 0N (remove valid-number (mapcat identity tickets)))
          (let [valid (cons mine (filter #(every? valid-number %) tickets))
                candidates (mapv (fn [col] (set (filter (fn [r] (every? #(accepts (rules r) (% col)) valid)) (range (count rules))))) (range (count rules)))
                solutions (atom [])]
            (letfn [(search [mapping used]
                      (when (< (count @solutions) 2)
                        (if (= (count mapping) (count rules)) (swap! solutions conj mapping)
                            (let [col (apply min-key #(count (set/difference (candidates %) used)) (remove #(contains? mapping %) (range (count rules))))]
                              (doseq [r (set/difference (candidates col) used)] (search (assoc mapping col r) (conj used r)))))))]
              (search {} #{}))
            (assert (= 1 (count @solutions)) "Impossible or ambiguous assignment")
            (reduce-kv (fn [answer col r] (if (str/starts-with? (first (rules r)) "departure") (* answer (mine col)) answer)) 1N (first @solutions)))))))
(let [s "departure class: 0-1 or 4-19\nrow: 0-5 or 8-19\nseat: 0-13 or 16-19\n\nyour ticket:\n11,12,13\n\nnearby tickets:\n3,9,18\n15,1,5\n5,14,9"] (assert (= 0N (solve s 1))) (assert (= 12N (solve s 2))))
(assert (= 71N (solve "class: 1-3 or 5-7\nrow: 6-11 or 33-44\nseat: 13-40 or 45-50\n\nyour ticket:\n7,1,14\n\nnearby tickets:\n7,3,47\n40,4,50\n55,2,20\n38,6,12" 1)))
(assert (try (solve "a: 0-9 or 20-30\nb: 0-9 or 20-30\n\nyour ticket:\n1,2\n\nnearby tickets:\n3,4" 2) false (catch AssertionError _ true)))
