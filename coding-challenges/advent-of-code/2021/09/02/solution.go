package main

import aoc2021 "github.com/natalie-o-perret/coding-challenges/advent-of-code/2021/golang"

func solve(source string) string { return aoc2021.Day09(source, 2) }
func main() {
	if solve("01221012210") != "45" {
		panic("equal-height basin ridge")
	}
	aoc2021.Run(solve, "0190190", "4")
}
