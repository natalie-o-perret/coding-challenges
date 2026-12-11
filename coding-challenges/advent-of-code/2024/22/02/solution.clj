(load-file "../solver.clj")
(assert (= 23 (solve "1\n2\n3\n2024" 2)))
(println (str "Clojure: " (solve (slurp "../input.txt") 2)))
