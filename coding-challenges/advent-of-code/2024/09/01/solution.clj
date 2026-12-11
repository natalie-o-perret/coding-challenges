(load-file "../solver.clj")
(assert (= 12 (solve "12023" false)))
(println (str "Clojure: " (solve (slurp "../input.txt") false)))
