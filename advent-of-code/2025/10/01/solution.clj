(load-file "../solver.clj")
(factory/self-test)
(println "Clojure:" (factory/solve (slurp "../input.txt") false))
