package main

import aoc2021 "github.com/natalie-o-perret/coding-challenges/advent-of-code/2021/golang"

func solve(source string) string { return aoc2021.Day03(source, 1) }
func main()                      { aoc2021.Run(solve, "01\n11\n10\n", "0") }
