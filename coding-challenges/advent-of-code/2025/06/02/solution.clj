(require '[clojure.string :as str])

(defn solve [source]
  (let [raw (str/split (str/replace (str/replace source "\r\n" "\n") #"\n+$" "") #"\n" -1)]
    (when (or (< (count raw) 2)
              (some #(not (re-matches #"[0-9 ]*" %)) (butlast raw))
              (not (re-matches #"[+* ]*" (last raw))))
      (throw (ex-info "invalid worksheet" {})))
    (let [width (apply max (map count raw))
          rows (mapv #(str % (apply str (repeat (- width (count %)) \space))) raw)
          columns (mapv (fn [col] (mapv #(nth % col) rows)) (range width))
          groups (filter #(not (every? #{\space} (first %)))
                         (partition-by #(every? #{\space} %) columns))]
      (when (empty? groups) (throw (ex-info "empty worksheet" {})))
      (reduce + 0N
              (map (fn [group]
                     (let [ops (remove #{\space} (map last group))
                           values (keep (fn [column]
                                          (let [digits (apply str (remove #{\space} (butlast column)))]
                                            (when (seq digits) (bigint digits)))) group)]
                       (when (or (not= 1 (count ops)) (empty? values))
                         (throw (ex-info "expected one operator per problem" {})))
                       (if (= \+ (first ops)) (reduce + 0N values) (reduce * 1N values))))
                   groups)))))

(assert (= 95 (solve " 12   3\n  4  25\n +   * \n")))
(assert (= 15 (solve "1 0\n2 3\n+ *\n")))
(println "Clojure:" (str (solve (slurp "../input.txt"))))
