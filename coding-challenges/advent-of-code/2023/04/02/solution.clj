(load-file "../../clojure/solver.clj")
(defn solve [source] (aoc2023.solver/solve 4 2 source))
(aoc2023.solver/check-example 4 2)
(println "Clojure:" (str (solve (slurp "../input.txt"))))
