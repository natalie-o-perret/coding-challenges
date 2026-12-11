(load-file "../../common/vm.clj")
(assert (= 1 (aoc2017.vm/mul-count "set h 2\nmul h 3\nsub h -1")))
(assert (= 7 (aoc2017.vm/coprocessor "set h 2\nmul h 3\nsub h -1")))
(println "Clojure:" (str (aoc2017.vm/coprocessor (slurp "../input.txt"))))
