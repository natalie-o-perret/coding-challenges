(load-file "../solver.clj")
(check-self)
(println (str "Clojure: " (solve (slurp "../input.txt") 2)))
