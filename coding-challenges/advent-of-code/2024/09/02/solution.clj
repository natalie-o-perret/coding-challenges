(load-file "../solver.clj")
(assert (= 12 (solve "12023" true)))
(println (str "Clojure: " (solve (slurp "../input.txt") true)))
