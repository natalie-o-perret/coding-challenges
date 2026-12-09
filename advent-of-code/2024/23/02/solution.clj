(load-file "../solver.clj")
(assert (= "a,b,c" (solve "a-b\nb-c\nc-a\nc-d" 2)))
(println (str "Clojure: " (solve (slurp "../input.txt") 2)))
