(load-file "../common.clj")
(assert (= 512 (solve "#..\n###\n###\n###\n###" 2)))
(println "Clojure:" (str (solve (slurp "../input.txt") 2)))
