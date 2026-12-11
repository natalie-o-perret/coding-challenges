(load-file "../solver.clj")
(assert (= 12 (aoc2017.day21/count-pixels "../.# => ##./#../...\n.#./..#/### => #..#/..../..../#..#" 2)))
(println "Clojure:" (aoc2017.day21/count-pixels (slurp "../input.txt") 18))
