(load-file "../common.clj")
(assert (= 4 (solve "#..\n###\n###\n###\n###" 1)))
(println "Clojure:" (str (solve (slurp "../input.txt") 1)))
