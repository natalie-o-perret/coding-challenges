(load-file "../../clojure/solver.clj")
(defn solve [source] (aoc2023.solver/solve 9 2 source))
(aoc2023.solver/check-example 9 2)
(println "Clojure:" (str (solve (slurp "../input.txt"))))
