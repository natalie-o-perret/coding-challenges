#load "../common.fsx"
assert (Common.solve "byr:1900 iyr:2015 eyr:2025 hgt:170cm hcl:#abcdef ecl:gry pid:012345678" 1 = 1I)
printfn "F#: %s" (string (Common.solve (System.IO.File.ReadAllText "../input.txt") 1))
