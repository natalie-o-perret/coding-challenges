(load-file "../solver.clj")
(assert (= 1 (solver/judge 65 8921 5 1 1)))
(assert (= 1 (solver/judge 65 8921 1056 4 8)))
(println "Clojure:" (solver/solve (slurp "../input.txt") 2))
