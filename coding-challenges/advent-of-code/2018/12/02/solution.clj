(load-file "../solver.clj")
(plants/checks)
(let [[state rules] (plants/parse (slurp "../input.txt"))]
  (println (str "Clojure: " (plants/grow state rules 50000000000))))
