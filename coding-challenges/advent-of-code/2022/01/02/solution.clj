(load-file (str (.getParent (java.io.File. *file*)) "/../solver.clj"))
(load-file (str (.getParent (java.io.File. *file*)) "/../../clojure-tests.clj"))
(self-test 1 2)
(println "Clojure:" (solve (slurp "../input.txt") 2))
