(load-file "../core.clj")
(assert (= 50 (guards/solve guards/sample 1)))
(assert (= 0 (guards/solve "[1518-01-01 00:00] Guard #1 begins shift" 1)))
(println "Clojure:" (guards/solve (slurp "../input.txt") 1))
