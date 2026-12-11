(load-file "../common.clj")
(assert (= 12 (solve "FFFFFFBLRL\nFFFFFFBLRR\nFFFFFFBRLR" 2)))
(println "Clojure:" (str (solve (slurp "../input.txt") 2)))
