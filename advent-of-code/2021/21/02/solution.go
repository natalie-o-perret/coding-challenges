package main

import aoc2021 "github.com/natalie-o-perret/coding-challenges/advent-of-code/2021/golang"

func solve(source string) string { return aoc2021.Day21(source, 2) }
func main() {
	aoc2021.Run(solve, "Player 1 starting position: 4\nPlayer 2 starting position: 8\n", "444356092776315")
}
