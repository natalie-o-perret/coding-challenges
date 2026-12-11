package main

import aoc2021 "github.com/natalie-o-perret/coding-challenges/advent-of-code/2021/golang"

func solve(source string) string { return aoc2021.Day13(source, 2) }
func main()                      { aoc2021.Run(solve, "0,0\n2,0\n\nfold along x=1\n", "#") }
