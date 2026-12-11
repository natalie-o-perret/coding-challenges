(load-file "../common.clj")
(assert (= 4 (solve "ab\nac\n\nb" 1)))
(println "Clojure:" (str (solve (slurp "../input.txt") 1)))
