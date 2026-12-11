(load-file "../../clojure/solver.clj")
(defn solve [source] (aoc2023.solver/solve 22 2 source))
(aoc2023.solver/check-example 22 2)
(println "Clojure:" (str (solve (slurp "../input.txt"))))
