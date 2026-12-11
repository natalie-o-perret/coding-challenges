(load-file "../solver.clj")
(assert (= 2 (solver/solve "ne,ne,sw,sw" 2)))
(assert (= 3 (solver/solve "ne,ne,ne" 2)))
(println "Clojure:" (solver/solve (slurp "../input.txt") 2))
