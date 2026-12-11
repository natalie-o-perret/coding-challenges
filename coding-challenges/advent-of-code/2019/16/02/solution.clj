(load-file "../solver.clj")
(aoc2019.day16/self-test)
(println (str "Clojure: " (aoc2019.day16/solve (slurp "../input.txt") 2)))
