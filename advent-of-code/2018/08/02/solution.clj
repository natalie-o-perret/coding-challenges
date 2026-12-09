(load-file "../tree.clj")
(tree/checks)
(println "Clojure:" (str (second (tree/solve (slurp "../input.txt")))))
