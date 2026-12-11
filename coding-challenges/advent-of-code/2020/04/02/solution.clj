(load-file "../common.clj")
(assert (= 0 (solve "byr:1900 iyr:2015 eyr:2025 hgt:170cm hcl:#abcdef ecl:gry pid:012345678" 2)))
(assert (= 1 (solve "byr:2000 iyr:2015 eyr:2025 hgt:170cm hcl:#abcdef ecl:gry pid:012345678" 2)))
(println "Clojure:" (str (solve (slurp "../input.txt") 2)))
