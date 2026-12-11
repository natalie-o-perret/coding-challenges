(load-file "../../common/assembunny.clj")
(assert (= 42 (aoc2016.assembunny/solve "cpy 41 a\ninc a\ninc a\ndec a\njnz a 2\ndec a" 0)))
(assert (= 1 (aoc2016.assembunny/solve "cpy c a" 1)))
(println "Clojure:" (aoc2016.assembunny/solve (slurp "../input.txt") (if (= "02" (.getName (java.io.File. (System/getProperty "user.dir")))) 1 0)))
