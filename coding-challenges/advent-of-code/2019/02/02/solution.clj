(load-file "../puzzle.clj")
(assert (puzzle/check))
(println (str "Clojure: " (puzzle/solve (slurp "../input.txt") 2)))
