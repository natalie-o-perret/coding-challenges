(load-file "../solver.clj")
(println "Clojure:" (str (solver/solve (slurp "../input.txt") 30000000)))
