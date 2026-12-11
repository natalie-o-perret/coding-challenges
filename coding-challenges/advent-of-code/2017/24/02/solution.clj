(load-file "../solver.clj")
(assert (= [4 4] (aoc2017.day24/bridges "0/1\n0/1\n1/1")))
(assert (= [9 3] (aoc2017.day24/bridges "0/9\n0/1\n1/1")))
(println "Clojure:" (second (aoc2017.day24/bridges (slurp "../input.txt"))))
