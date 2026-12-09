(require '[clojure.string :as str])
(import '[java.math BigInteger])
(defn solve [source rows]
  (let [text (str/trim source)]
    (when-not (and (re-matches #"[.^]+" text) (<= 0 rows)) (throw (ex-info "Invalid row" {})))
    (let [^BigInteger initial (BigInteger. (str/replace (str/replace text "." "0") "^" "1") 2)
          ^BigInteger mask (.subtract (.shiftLeft BigInteger/ONE (count text)) BigInteger/ONE)]
      (loop [^BigInteger row initial, i 0, safe 0]
        (if (= i rows) safe
            (recur (.and (.xor (.shiftLeft row 1) (.shiftRight row 1)) mask)
                   (inc i) (+ safe (- (count text) (.bitCount row)))))))))
(assert (= 38 (solve ".^^.^.^^^^" 10)))
(assert (= 1 (solve "^" 2)))
(assert (= 126 (solve (str "^" (apply str (repeat 63 \.)) "^") 2)))
(println (str "Clojure: " (solve (slurp "../input.txt") 400000)))
