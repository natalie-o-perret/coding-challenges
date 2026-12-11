(load-file "../solver.clj")
(assert (= 2 (solver/solve "0 <-> 2\n1 <-> 1\n2 <-> 0" 2)))
(assert (= 1 (solver/solve "0 <-> 0" 2)))
(println "Clojure:" (solver/solve (slurp "../input.txt") 2))
