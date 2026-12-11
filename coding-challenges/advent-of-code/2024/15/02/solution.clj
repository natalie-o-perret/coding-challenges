(load-file "../solver.clj")
(assert (= 105 (solve "#####\n#@O.#\n#####\n\n>>" true)))
(println (str "Clojure: " (solve (slurp "../input.txt") true)))
