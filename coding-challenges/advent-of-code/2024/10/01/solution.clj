(load-file "../solver.clj")
(assert (= 1 (solve "0123456789" false)))
(println (str "Clojure: " (solve (slurp "../input.txt") false)))
