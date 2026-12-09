(require '[clojure.string :as str])

(defn number [s]
  (when-not (re-matches #"[0-9]+" s) (throw (ex-info "invalid ID" {})))
  (bigint s))

(defn solve [source]
  (let [sections (str/split (str/trim (str/replace source "\r\n" "\n")) #"\n\n" -1)]
    (when-not (= 2 (count sections)) (throw (ex-info "expected ranges and IDs" {})))
    (doseq [id (str/split-lines (sections 1))] (number id))
    (let [ranges (sort (map (fn [line]
                              (let [parts (str/split line #"-" -1)]
                                (when-not (= 2 (count parts)) (throw (ex-info "invalid range" {})))
                                (let [[low high] (mapv number parts)]
                                  (when (> low high) (throw (ex-info "reversed range" {})))
                                  [low high])))
                            (str/split-lines (sections 0))))]
      (first (reduce (fn [[total end] [low high]]
                       [(+ total (max 0N (inc (- high (max low (inc end)))))) (max end high)])
                     [0N -1N] ranges)))))

(assert (= 6 (solve "2-4\n4-6\n9-9\n\n1\n2\n6\n9\n")))
(assert (= 2 (solve "0-0\n1-1\n0-1\n\n9\n")))
(println "Clojure:" (str (solve (slurp "../input.txt"))))
