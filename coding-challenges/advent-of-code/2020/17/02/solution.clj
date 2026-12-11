(load-file "../solver.clj")
(println "Clojure:" (str (solver/solve (slurp "../input.txt") 4 6)))
