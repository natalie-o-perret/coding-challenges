(load-file "../steps.clj")
(steps/checks)
(println "Clojure:" (str (second (steps/solve (slurp "../input.txt") 5 60))))
