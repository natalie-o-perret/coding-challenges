(load-file "../solver.clj")
(checks)
(println (str "Clojure: " (answer (slurp "../input.txt") false)))
