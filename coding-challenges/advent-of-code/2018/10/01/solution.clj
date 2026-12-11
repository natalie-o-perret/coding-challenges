(load-file "../solver.clj")
(sky/checks)
(let [points (sky/parse (slurp "../input.txt"))]
  (println (str "Clojure: " (sky/render points (sky/alignment points)))))
