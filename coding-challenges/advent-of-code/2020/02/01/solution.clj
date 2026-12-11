(load-file "../common.clj")
(assert (= 2 (solve "1-3 a: abcde\n1-3 b: cdefg\n2-9 c: ccccccccc" 1)))
(println "Clojure:" (str (solve (slurp "../input.txt") 1)))
