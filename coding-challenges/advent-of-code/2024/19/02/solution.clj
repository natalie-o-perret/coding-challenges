(load-file "../solver.clj")
(assert (= 3 (solve "a, aa\n\naaa\nb" 2)))
(println (str "Clojure: " (solve (slurp "../input.txt") 2)))
