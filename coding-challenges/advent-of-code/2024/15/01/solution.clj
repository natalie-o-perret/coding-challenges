(load-file "../solver.clj")
(assert (= 103 (solve "#####\n#@O.#\n#####\n\n>" false)))
(println (str "Clojure: " (solve (slurp "../input.txt") false)))
