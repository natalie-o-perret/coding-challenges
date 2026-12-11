(load-file "../solver.clj")
(assert (= 3 (solve "#####\n#S.E#\n#####" true)))
(println (str "Clojure: " (solve (slurp "../input.txt") true)))
