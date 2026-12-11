(load-file "../core.clj")
(assert (= 792 (guards/solve guards/sample 2)))
(assert (= 0 (guards/solve "[1518-01-01 00:00] Guard #1 begins shift" 2)))
(println "Clojure:" (guards/solve (slurp "../input.txt") 2))
