package main

import (
	"fmt"
	aoc2016 "github.com/natalie-o-perret/coding-challenges/advent-of-code/2016/common"
	"os"
)

func solve(text string) int64 { return aoc2016.ClockSeed(text) }
func main() {
	aoc2016.AssembunnySelfTest()
	if solve("dec a\nout a\ninc a\nout a\njnz 1 -4") != 1 {
		panic("assertion failed")
	}
	input, err := os.ReadFile("../input.txt")
	if err != nil {
		panic(err)
	}
	fmt.Printf("Go: %d\n", solve(string(input)))
}
