package main

import aoc2021 "github.com/natalie-o-perret/coding-challenges/advent-of-code/2021/golang"

func solve(source string) string { return aoc2021.Day10(source, 1) }
func main()                      { aoc2021.Run(solve, "(\n[\n{\n(]\n", "57") }
