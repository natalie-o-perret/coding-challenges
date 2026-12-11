(load-file "../solver.clj")
(assert (= "1" (solve "ta-a\na-b\nb-ta" 1)))
(println (str "Clojure: " (solve (slurp "../input.txt") 1)))
