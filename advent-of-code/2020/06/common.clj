(require '[clojure.string :as str] '[clojure.set :as set])

(defn solve [text part]
  (reduce + 0
          (for [block (str/split (str/trim (str/replace text "\r\n" "\n")) #"\n\s*\n")]
            (let [people (str/split-lines block)]
              (assert (and (seq people) (every? #(re-matches #"[a-z]+" %) people)) "invalid questionnaire")
              (count (reduce (if (= part 1) set/union set/intersection) (map set people)))))))
