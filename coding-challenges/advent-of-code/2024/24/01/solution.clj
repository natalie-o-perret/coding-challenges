(load-file "../solver.clj")
(defn solve [source] (apply crossed-wires/evaluate (crossed-wires/parse source)))
(crossed-wires/self-test)
(println "Clojure:" (str (solve (slurp "../input.txt"))))
