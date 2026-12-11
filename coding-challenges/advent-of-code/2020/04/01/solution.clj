(load-file "../common.clj")
(assert (= 1 (solve "byr:1900 iyr:2015 eyr:2025 hgt:170cm hcl:#abcdef ecl:gry pid:012345678" 1)))
(println "Clojure:" (str (solve (slurp "../input.txt") 1)))
