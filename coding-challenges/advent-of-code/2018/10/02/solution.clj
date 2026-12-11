(load-file "../solver.clj")
(sky/checks)
(println (str "Clojure: " (sky/alignment (sky/parse (slurp "../input.txt")))))
