(require '[clojure.string :as str])

(defn number [s]
  (when-not (re-matches #"[0-9]+" s) (throw (ex-info "invalid ID" {})))
  (bigint s))

(defn solve [source]
  (let [sections (str/split (str/trim (str/replace source "\r\n" "\n")) #"\n\n" -1)]
    (when-not (= 2 (count sections)) (throw (ex-info "expected ranges and IDs" {})))
    (let [ranges (mapv (fn [line]
                         (let [parts (str/split line #"-" -1)]
                           (when-not (= 2 (count parts)) (throw (ex-info "invalid range" {})))
                           (let [[low high] (mapv number parts)]
                             (when (> low high) (throw (ex-info "reversed range" {})))
                             [low high])))
                       (str/split-lines (sections 0)))]
      (count (filter (fn [id] (some (fn [[low high]] (<= low id high)) ranges))
                     (map number (str/split-lines (sections 1))))))))

(assert (= 3 (solve "2-4\n4-6\n9-9\n\n1\n2\n6\n9\n")))
(assert (= 2 (solve "0-0\n\n0\n0\n1\n")))
(println "Clojure:" (solve (slurp "../input.txt")))
