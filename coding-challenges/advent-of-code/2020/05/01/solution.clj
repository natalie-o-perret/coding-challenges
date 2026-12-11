(load-file "../common.clj")
(assert (= 820 (solve "BFFFBBFRRR\nFFFBBBFRRR\nBBFFBBFRLL" 1)))
(println "Clojure:" (str (solve (slurp "../input.txt") 1)))
