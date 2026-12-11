(load-file "../jigsaw.clj")

(defn corner-product [source] (jigsaw/solve source 1))

(jigsaw/check)
(println "Clojure:" (str (corner-product (slurp "../input.txt"))))
