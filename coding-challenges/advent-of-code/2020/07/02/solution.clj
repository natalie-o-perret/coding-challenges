(load-file "../common.clj")
(assert (= 8 (solve "shiny gold bags contain 2 dark red bags.\ndark red bags contain 3 muted blue bags.\nmuted blue bags contain no other bags.\nbright white bags contain 1 shiny gold bag." 2)))
(println "Clojure:" (str (solve (slurp "../input.txt") 2)))
