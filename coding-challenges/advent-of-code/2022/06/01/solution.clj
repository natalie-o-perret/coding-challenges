(load-file "../solver.clj")
(load-file "../../clojure-tests.clj")
(self-test 6 1)
(println "Clojure:" (solve (slurp "../input.txt") 1))
