package main

import aoc2021 "github.com/natalie-o-perret/coding-challenges/advent-of-code/2021/golang"

func solve(source string) string { return aoc2021.Day05(source, 2) }
func main()                      { aoc2021.Run(solve, "0,0 -> 2,0\n1,0 -> 1,2\n0,0 -> 2,2\n", "3") }
