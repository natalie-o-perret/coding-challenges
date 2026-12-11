(require '[clojure.string :as str])

(defn solve [source]
  (let [counts (for [identifier (remove str/blank? (str/split source #"\s+"))]
                 (do (assert (re-matches #"[a-z]+" identifier) "invalid ID")
                     (set (vals (frequencies identifier)))))]
    (*' (count (filter #(% 2) counts)) (count (filter #(% 3) counts)))))

(assert (= 12 (solve "abcdef bababc abbcde abcccd aabcdd abcdee ababab")))
(assert (= 0 (solve "aaaa")))
(println (str "Clojure: " (solve (slurp "../input.txt"))))
