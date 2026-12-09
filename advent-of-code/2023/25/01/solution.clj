(load-file "../../clojure/solver.clj")
(defn solve [source] (aoc2023.solver/solve 25 1 source))
(aoc2023.solver/check-example 25 1)
(println "Clojure:" (str (solve (slurp "../input.txt"))))
