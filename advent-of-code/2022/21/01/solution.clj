(load-file "../solver.clj")
(load-file "../../clojure-tests.clj")
(self-test 21 1)
(println "Clojure:" (str (solve (slurp "../input.txt") 1)))
