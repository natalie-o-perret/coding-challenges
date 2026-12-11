(load-file "../solver.clj")
(assert (= 15887950 (step-secret 123)))
(assert (= 37327623 (solve "1\n10\n100\n2024" 1)))
(println (str "Clojure: " (solve (slurp "../input.txt") 1)))
