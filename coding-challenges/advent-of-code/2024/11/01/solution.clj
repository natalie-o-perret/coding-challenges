(load-file "../solver.clj")
(assert (= 1 (solve "0" 1)))
(println (str "Clojure: " (solve (slurp "../input.txt") 25)))
