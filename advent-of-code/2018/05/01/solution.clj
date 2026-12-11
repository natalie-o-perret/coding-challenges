(require '[clojure.string :as str])
(defn solve [source]
  (let [p (str/trim source)]
    (assert (re-matches #"[A-Za-z]*" p) "Expected ASCII letters")
    (count (reduce (fn [s c] (if (and (seq s) (= 32 (bit-xor (int (peek s)) (int c)))) (pop s) (conj s c))) [] p))))
(assert (= 10 (solve "dabAcCaCBAcCcaDA")))
(assert (= 0 (solve "abBA")))
(assert (= 6 (solve "aabAAB")))
(println "Clojure:" (solve (slurp "../input.txt")))
