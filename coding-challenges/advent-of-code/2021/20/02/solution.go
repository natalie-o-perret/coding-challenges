package main

import (
	aoc2021 "github.com/natalie-o-perret/coding-challenges/advent-of-code/2021/golang"
	"strings"
)

func solve(source string) string { return aoc2021.Day20(source, 2) }
func main()                      { aoc2021.Run(solve, strings.Repeat(".", 512)+"\n\n#\n", "0") }
