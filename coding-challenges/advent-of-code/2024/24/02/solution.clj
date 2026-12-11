(load-file "../solver.clj")
(defn solve [source] (let [[values gates] (crossed-wires/parse source)] (crossed-wires/repair values gates 4)))
(crossed-wires/self-test)
(println "Clojure:" (solve (slurp "../input.txt")))
