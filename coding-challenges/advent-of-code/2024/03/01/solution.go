package main

import (
	"fmt"
	"math/big"
	"os"
	"regexp"
	"strconv"
	"strings"
)

func number(s string) int64 {
	n, e := strconv.ParseInt(strings.TrimSpace(s), 10, 64)
	if e != nil {
		panic(e)
	}
	return n
}
func addChecked(a, b int64) int64 {
	n := new(big.Int).Add(big.NewInt(a), big.NewInt(b))
	if !n.IsInt64() {
		panic("answer overflow")
	}
	return n.Int64()
}
func solve(source string, part2 bool) int64 {
	pattern := regexp.MustCompile(`mul\(([0-9]{1,3}),([0-9]{1,3})\)|do\(\)|don't\(\)`)
	enabled, total := true, int64(0)
	for _, m := range pattern.FindAllStringSubmatch(source, -1) {
		if m[0] == "do()" {
			enabled = true
		} else if m[0] == "don't()" {
			enabled = false
		} else if enabled || !part2 {
			total = addChecked(total, number(m[1])*number(m[2]))
		}
	}
	return total
}

func main() {
	if solve("mul(2,3)don't()mul(5,4)do()mul(3,7)mul(1000,2)", false) != 47 || solve("mul(2,3)don't()mul(5,4)do()mul(3,7)mul(1000,2)", true) != 27 {
		panic("example assertion failed")
	}
	s, e := os.ReadFile("../input.txt")
	if e != nil {
		panic(e)
	}
	fmt.Printf("Go: %d\n", solve(string(s), false))
}
