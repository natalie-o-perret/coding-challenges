(require '[clojure.string :as str])
(defn solve [s part]
  (count (filter true?
                 (for [line (str/split-lines (str/trim s))
                       :let [[a b c d] (map parse-long (re-seq #"\d+" line))]]
                   (if (= part 1)
                     (or (<= a c d b) (<= c a b d))
                     (<= (max a c) (min b d)))))))
