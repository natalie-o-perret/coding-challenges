(require '[clojure.string :as str])
(declare stones)
(def stones (memoize (fn [v n]
                       (cond
                         (zero? n) 1N
                         (zero? v) (stones 1N (dec n))
                         :else (let [text (str v) half (quot (count text) 2)]
                                 (if (even? (count text))
                                   (+' (stones (bigint (subs text 0 half)) (dec n)) (stones (bigint (subs text half)) (dec n)))
                                   (stones (*' 2024 v) (dec n))))))))
(defn solve [source n]
  (let [fields (str/split (str/trim source) #"\s+")]
    (assert (and (seq fields) (every? #(re-matches #"[0-9]+" %) fields)))
    (reduce +' 0 (map #(stones (bigint %) n) fields))))
(assert (= 55312 (solve "125 17" 25)))
(assert (= 65601038650482 (solve "125 17" 75)))
(assert (= 2 (solve "1000" 1)))
