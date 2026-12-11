(load-file "../solver.clj")
(assert (= 8108 (solver/solve "flqrgnkx" 1)))
(println "Clojure:" (solver/solve (slurp "../input.txt") 1))
