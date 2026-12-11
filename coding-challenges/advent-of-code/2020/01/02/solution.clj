(load-file "../common.clj")
(assert (= 1020100 (solve "1010\n1010\n1000\n500\n520" 1)))
(assert (= 260000000 (solve "1010\n1010\n1000\n500\n520" 2)))
(println "Clojure:" (str (solve (slurp "../input.txt") 2)))
