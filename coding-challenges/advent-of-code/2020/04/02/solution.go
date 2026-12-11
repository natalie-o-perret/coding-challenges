package main

import (
	"fmt"
	day "github.com/natalie-o-perret/coding-challenges/advent-of-code/2020/04"
	"os"
)

func main() {
	if day.Solve("byr:2000 iyr:2015 eyr:2025 hgt:170cm hcl:#abcdef ecl:amb|blu pid:012345678", 2) != 0 {
		panic("eye colour assertion")
	}
	if day.Solve("byr:1900 iyr:2015 eyr:2025 hgt:170cm hcl:#abcdef ecl:gry pid:012345678", 2) != 0 || day.Solve("byr:2000 iyr:2015 eyr:2025 hgt:170cm hcl:#abcdef ecl:gry pid:012345678", 2) != 1 {
		panic("passport assertion")
	}
	data, e := os.ReadFile("../input.txt")
	if e != nil {
		panic(e)
	}
	fmt.Printf("Go: %d\n", day.Solve(string(data), 2))
}
