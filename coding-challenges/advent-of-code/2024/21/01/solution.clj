(load-file "../solver.clj")
(assert (= 1972 (solve "029A" 2)))
(assert (= 126384 (solve "029A\n980A\n179A\n456A\n379A" 2)))
(println (str "Clojure: " (solve (slurp "../input.txt") 2)))
