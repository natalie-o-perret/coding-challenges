(load-file "../solver.clj")
(assert (= 2 (solver/solve "0 <-> 2\n1 <-> 1\n2 <-> 0" 1)))
(println "Clojure:" (solver/solve (slurp "../input.txt") 1))
