(require '[clojure.string :as str])
(load-file "../../common/knot.clj")
(defn solve [source]
  (let [lengths (mapv parse-long (str/split (str/replace source #"[\r\n]+$" "") #"," -1))]
    (assert (every? #(and % (<= 0 % 256)) lengths))
    (let [ring (aoc2017.knot/sparse lengths 256 1)] (* (ring 0) (ring 1)))))
(assert (= [3 4] (subvec (aoc2017.knot/sparse [3 4 1 5] 5 1) 0 2)))
(assert (= 0 (solve "1,2,3")))
(println "Clojure:" (solve (slurp "../input.txt")))
