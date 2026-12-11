(load-file "../solver.clj")
(assert (= "1,2" (solve "1,0\n1,1\n1,2" 2 3 0)))
(assert (= "0,0" (solve "0,0" 2 3 0)))
(println (str "Clojure: " (solve (slurp "../input.txt") 2 71 1024)))
