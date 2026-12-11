package main

import aoc2021 "github.com/natalie-o-perret/coding-challenges/advent-of-code/2021/golang"

func solve(source string) string { return aoc2021.Day19(source, 1) }
func main()                      { aoc2021.Run(solve, "--- scanner 0 ---\n0,0,0\n1,2,3\n", "2") }
