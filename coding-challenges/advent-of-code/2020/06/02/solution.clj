(load-file "../common.clj")
(assert (= 2 (solve "ab\nac\n\nb" 2)))
(println "Clojure:" (str (solve (slurp "../input.txt") 2)))
