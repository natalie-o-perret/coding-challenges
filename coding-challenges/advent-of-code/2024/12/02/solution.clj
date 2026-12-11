(load-file "../solver.clj")
(assert (= 4 (solve "A" true)))
(println (str "Clojure: " (solve (slurp "../input.txt") true)))
