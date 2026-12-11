(load-file "../solver.clj")
(assert (= 1 (solve "a, aa\n\naaa\nb" 1)))
(println (str "Clojure: " (solve (slurp "../input.txt") 1)))
