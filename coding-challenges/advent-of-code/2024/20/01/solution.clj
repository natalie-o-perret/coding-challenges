(load-file "../solver.clj")
(assert (= 1 (solve "S#E.\n....\n...." 2 2)))
(println (str "Clojure: " (solve (slurp "../input.txt") 2 100)))
