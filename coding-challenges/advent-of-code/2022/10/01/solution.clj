(load-file "../solver.clj")
(load-file "../../clojure-tests.clj")
(self-test 10 1)
(println "Clojure:" (solve (slurp "../input.txt") 1))
