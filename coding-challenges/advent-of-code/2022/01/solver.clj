(require '[clojure.string :as str])
(defn solve [s part]
  (let [totals (sort > (map #(reduce + (map parse-long (str/split-lines %))) (str/split (str/trim s) #"\n\s*\n")))]
    (reduce + (take (if (= part 1) 1 3) totals))))
