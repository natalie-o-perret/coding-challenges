(require '[clojure.string :as str])

(defn solve [source]
  (doseq [identifier (remove str/blank? (str/split source #"\s+"))]
    (assert (re-matches #"[a-z]+" identifier) "invalid ID"))
  (loop [ids (remove str/blank? (str/split source #"\s+")) seen {}]
    (assert (seq ids) "no pair differs at exactly one position")
    (let [identifier (first ids)
          _ (assert (re-matches #"[a-z]+" identifier) "invalid ID")
          signatures (map (fn [i] [[i (str (subs identifier 0 i) (subs identifier (inc i)))] (nth identifier i)]) (range (count identifier)))
          answer (some (fn [[key character]] (when (and (contains? seen key) (not= character (seen key))) (second key))) signatures)]
      (if (some? answer) answer (recur (rest ids) (into seen signatures))))))

(assert (= "fgij" (solve "abcde fghij klmno pqrst fguij axcye wvxyz")))
(assert (= "ac" (solve "abc abc axc")))
(assert (= "fgij" (solve "ab ba abc fghij fguij")))
(println (str "Clojure: " (solve (slurp "../input.txt"))))
