(load-file "../../clojure/solver.clj")
(defn solve [source] (aoc2023.solver/solve 8 1 source))
(aoc2023.solver/check-example 8 1)
(println "Clojure:" (str (solve (slurp "../input.txt"))))
