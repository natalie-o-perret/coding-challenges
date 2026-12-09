(load-file "../solver.clj")
(assert (= 2 (solve "#####\n#S.E#\n#####" false)))
(println (str "Clojure: " (solve (slurp "../input.txt") false)))
