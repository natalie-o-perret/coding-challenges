(load-file "../jigsaw.clj")

(defn water-roughness [source] (jigsaw/solve source 2))

(jigsaw/check)
(println "Clojure:" (str (water-roughness (slurp "../input.txt"))))
