(require '[clojure.string :as str])

(defn solve [source]
  (let [rows (str/split (str/replace (str/replace source "\r\n" "\n") #"\n+$" "") #"\n" -1)
        data (butlast rows)
        operators (last rows)]
    (when (or (< (count rows) 2)
              (some #(not (re-matches #"[0-9 ]*" %)) data)
              (not (re-matches #"[+* ]*" operators)))
      (throw (ex-info "invalid worksheet" {})))
    (let [tokens #(re-seq #"\S+" %)
          ops (vec (tokens operators))
          numbers (mapv #(mapv bigint (tokens %)) data)]
      (when (or (empty? ops) (some #(not (#{"+" "*"} %)) ops) (some #(not= (count ops) (count %)) numbers))
        (throw (ex-info "ragged worksheet" {})))
      (reduce + 0N (map-indexed (fn [col op]
                                  (reduce (if (= op "+") + *) (if (= op "+") 0N 1N)
                                          (map #(nth % col) numbers))) ops)))))

(assert (= 91 (solve " 12   3\n  4  25\n +   * \n")))
(assert (= 3 (solve "1 0\n2 3\n+ *\n")))
(println "Clojure:" (str (solve (slurp "../input.txt"))))
