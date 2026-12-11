(require '[clojure.string :as str])
(defn solve [source]
  (let [p (str/trim source)]
    (assert (re-matches #"[A-Za-z]*" p) "Expected ASCII letters")
    (apply min (for [skip (range 97 123)]
                 (count (reduce (fn [s c]
                                  (cond (= skip (bit-or 32 (int c))) s
                                        (and (seq s) (= 32 (bit-xor (int (peek s)) (int c)))) (pop s)
                                        :else (conj s c))) [] p))))))
(assert (= 4 (solve "dabAcCaCBAcCcaDA")))
(assert (= 0 (solve "abBA")))
(assert (= 0 (solve "aabAAB")))
(println "Clojure:" (solve (slurp "../input.txt")))
