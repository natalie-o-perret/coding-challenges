(load-file "../solver.clj")
(aoc2019.day15/self-test)
(println (str "Clojure: " (aoc2019.day15/solve (slurp "../input.txt") 2)))
