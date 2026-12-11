(load-file "../common.clj")
(assert (= 0 (solve "jmp +0\nacc +4" 1)))
(println "Clojure:" (str (solve (slurp "../input.txt") 1)))
