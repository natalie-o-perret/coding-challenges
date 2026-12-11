(load-file "../solver.clj")
(assert (= 0 (cost [2N 2N 4N 4N 3N 3N] nil)))
(println (str "Clojure: " (solve (slurp "../input.txt") false)))
