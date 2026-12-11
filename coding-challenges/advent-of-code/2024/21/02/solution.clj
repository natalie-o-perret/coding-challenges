(load-file "../solver.clj")
(assert (= 2379451789590 (solve "029A" 25)))
(assert (= 154115708116294 (solve "029A\n980A\n179A\n456A\n379A" 25)))
(println (str "Clojure: " (solve (slurp "../input.txt") 25)))
