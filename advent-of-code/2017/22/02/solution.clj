(load-file "../solver.clj")
(assert (= 5 (aoc2017.day22/infect "..#\n#..\n..." 7 false)))
(assert (= 26 (aoc2017.day22/infect "..#\n#..\n..." 100 true)))
(println "Clojure:" (aoc2017.day22/infect (slurp "../input.txt") 10000000 true))
