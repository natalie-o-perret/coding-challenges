(load-file "../solver.clj")
(assert (= "4" (solve "1,0\n1,1\n1,2" 1 3 2)))
(assert (= "-1" (solve "0,0" 1 3 1)))
(println (str "Clojure: " (solve (slurp "../input.txt") 1 71 1024)))
