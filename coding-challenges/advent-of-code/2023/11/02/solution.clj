(load-file "../../clojure/solver.clj")
(defn solve [source] (aoc2023.solver/solve 11 2 source))
(aoc2023.solver/check-example 11 2)
(println "Clojure:" (str (solve (slurp "../input.txt"))))
