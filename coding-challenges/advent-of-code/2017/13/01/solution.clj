(load-file "../solver.clj")
(assert (= 24 (solver/solve "0: 3\n1: 2\n4: 4\n6: 4" 1)))
(assert (= 1 (solver/solve "1: 1" 1)))
(println "Clojure:" (solver/solve (slurp "../input.txt") 1))
