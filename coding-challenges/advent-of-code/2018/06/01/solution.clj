(load-file "../core.clj")
(assert (= 17 (coordinates/solve "1, 1\n1, 6\n8, 3\n3, 4\n5, 5\n8, 9" 1 10000)))
(assert (= 0 (coordinates/solve "0,0" 1 10000)))
(println "Clojure:" (coordinates/solve (slurp "../input.txt") 1 10000))
