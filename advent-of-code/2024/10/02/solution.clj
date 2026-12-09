(load-file "../solver.clj")
(assert (= 1 (solve "0123456789" true)))
(println (str "Clojure: " (solve (slurp "../input.txt") true)))
