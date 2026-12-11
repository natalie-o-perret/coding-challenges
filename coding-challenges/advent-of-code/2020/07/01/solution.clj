(load-file "../common.clj")
(assert (= 1 (solve "shiny gold bags contain 2 dark red bags.\ndark red bags contain 3 muted blue bags.\nmuted blue bags contain no other bags.\nbright white bags contain 1 shiny gold bag." 1)))
(println "Clojure:" (str (solve (slurp "../input.txt") 1)))
