(load-file "../solver.clj")
(assert (= 1 (aoc2017.day20/closest "p=<0,0,0>, v=<2,0,0>, a=<0,0,0>\np=<99999,0,0>, v=<1,0,0>, a=<0,0,0>")))
(assert (= 0 (aoc2017.day20/survivors "p=<0,0,0>, v=<1,0,0>, a=<0,0,0>\np=<4000,0,0>, v=<-1,0,0>, a=<0,0,0>")))
(println "Clojure:" (aoc2017.day20/survivors (slurp "../input.txt")))
