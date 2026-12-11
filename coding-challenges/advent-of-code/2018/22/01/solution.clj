(load-file "../solver.clj")
(check)
(defn solve [source] (risk source))
(println (str "Clojure: " (solve (slurp "../input.txt"))))
