(load-file "../solver.clj")
(load-file "../../clojure-tests.clj")
(self-test 21 2)
(println "Clojure:" (str (solve (slurp "../input.txt") 2)))
