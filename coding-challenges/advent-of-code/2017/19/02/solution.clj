(load-file "../solver.clj")
(assert (= ["A" 2] (aoc2017.day19/trace " |\n A\n")))
(println "Clojure:" (second (aoc2017.day19/trace (slurp "../input.txt"))))
