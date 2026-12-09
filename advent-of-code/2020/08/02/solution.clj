(load-file "../common.clj")
(assert (= 4 (solve "jmp +0\nacc +4" 2)))
(assert (= 10 (solve "nop +0\nacc +3\njmp -1\nacc +7" 2)))
(println "Clojure:" (str (solve (slurp "../input.txt") 2)))
