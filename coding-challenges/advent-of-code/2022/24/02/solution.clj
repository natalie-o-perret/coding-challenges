(load-file "../solver.clj")
(load-file "../../clojure-tests.clj")
(self-test 24 2)
(println "Clojure:" (solve (slurp "../input.txt") 2))
