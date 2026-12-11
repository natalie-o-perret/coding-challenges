package main

import aoc2021 "github.com/natalie-o-perret/coding-challenges/advent-of-code/2021/golang"

func solve(source string) string { return aoc2021.Day22(source, 1) }
func main() {
	aoc2021.Run(solve, "on x=-51..-49,y=0..0,z=0..0\non x=50..51,y=0..0,z=0..0\noff x=-50..-50,y=0..0,z=0..0\n", "2")
}
