(load-file "../../common/vm.clj")
(assert (= 4 (aoc2017.vm/recover "set a 1\nadd a 2\nmul a a\nmod a 5\nsnd a\nset a 0\nrcv a\njgz a -1\nset a 1\njgz a -2")))
(assert (= 3 (aoc2017.vm/duet "snd 1\nsnd 2\nsnd p\nrcv a\nrcv b\nrcv c\nrcv d")))
(println "Clojure:" (str (aoc2017.vm/recover (slurp "../input.txt"))))
