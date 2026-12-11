(load-file "../tree.clj")
(tree/checks)
(println "Clojure:" (str (first (tree/solve (slurp "../input.txt")))))
