(load-file "../solver.clj")
(println "Clojure:" (str (solver/solve (slurp "../input.txt") 3 6)))
