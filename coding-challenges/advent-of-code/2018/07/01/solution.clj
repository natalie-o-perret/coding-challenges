(load-file "../steps.clj")
(steps/checks)
(println "Clojure:" (first (steps/solve (slurp "../input.txt") 1 0)))
