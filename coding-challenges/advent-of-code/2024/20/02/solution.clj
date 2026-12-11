(load-file "../solver.clj")
(assert (= 1 (solve "S#E.\n....\n...." 20 2)))
(println (str "Clojure: " (solve (slurp "../input.txt") 20 100)))
