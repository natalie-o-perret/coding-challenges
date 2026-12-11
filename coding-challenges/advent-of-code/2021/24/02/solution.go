package main

import aoc2021 "github.com/natalie-o-perret/coding-challenges/advent-of-code/2021/golang"

func solve(source string) string { return aoc2021.Day24(source, 2) }
func main()                      { aoc2021.Run(solve, "inp z\ninp x\nmul z 3\neql z x\n", "11") }
