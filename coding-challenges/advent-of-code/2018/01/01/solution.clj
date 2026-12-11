(require '[clojure.string :as str])

(defn solve [source]
  (let [tokens (remove str/blank? (str/split source #"\s+"))]
    (assert (seq tokens) "empty frequency list")
    (reduce +' 0N (map #(do (assert (re-matches #"[+-]?[0-9]+" %) "invalid frequency") (bigint %)) tokens))))

(assert (= 3 (solve "+1\n-2\n+3\n+1")))
(assert (= 0 (solve "-4\n+4")))
(println (str "Clojure: " (solve (slurp "../input.txt"))))
