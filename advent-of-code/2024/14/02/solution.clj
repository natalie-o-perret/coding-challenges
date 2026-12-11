(load-file "../solver.clj")
(assert (= 0 (solve "p=0,0 v=0,0" true 101 103)))
(println (str "Clojure: " (solve (slurp "../input.txt") true 101 103)))
