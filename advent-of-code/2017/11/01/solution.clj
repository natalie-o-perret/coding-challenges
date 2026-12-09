(load-file "../solver.clj")
(assert (= 0 (solver/solve "ne,ne,sw,sw" 1)))
(assert (= 3 (solver/solve "se,sw,se,sw,sw" 1)))
(println "Clojure:" (solver/solve (slurp "../input.txt") 1))
