(load-file "../combat.clj")
(combat/check)
(println (str "Clojure: " (combat/solve (slurp "../input.txt") false)))
