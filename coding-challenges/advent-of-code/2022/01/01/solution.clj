(load-file (str (.getParent (java.io.File. *file*)) "/../solver.clj"))
(load-file (str (.getParent (java.io.File. *file*)) "/../../clojure-tests.clj"))
(self-test 1 1)
(println "Clojure:" (solve (slurp "../input.txt") 1))
