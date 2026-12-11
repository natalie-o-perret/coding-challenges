(require '[clojure.string :as str])
(load-file "../../common/knot.clj")
(defn solve [source]
  (apply str (map #(format "%02x" %) (aoc2017.knot/knot-hash (str/replace source #"[\r\n]+$" "")))))
(assert (= "a2582a3a0e66e6e86e3812dcb672a272" (solve "")))
(assert (= "3efbe78a8d82f29979031a4aa0b16a9d" (solve "1,2,3\n")))
(println "Clojure:" (solve (slurp "../input.txt")))
