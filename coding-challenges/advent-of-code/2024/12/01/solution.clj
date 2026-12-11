(load-file "../solver.clj")
(assert (= 4 (solve "A" false)))
(println (str "Clojure: " (solve (slurp "../input.txt") false)))
