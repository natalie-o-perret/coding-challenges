package main

import aoc2021 "github.com/natalie-o-perret/coding-challenges/advent-of-code/2021/golang"

func solve(source string) string { return aoc2021.Day17(source, 2) }
func main()                      { aoc2021.Run(solve, "target area: x=-30..-20, y=-10..-5", "112") }
