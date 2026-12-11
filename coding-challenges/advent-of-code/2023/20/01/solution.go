package main

import (
	"fmt"
	"github.com/natalie-o-perret/coding-challenges/advent-of-code/2023/aoc2023"
	"os"
)

func solve(source string) string { return aoc2023.Solve(20, 1, source) }

func main() {
	aoc2023.Check(20, 1)
	input, err := os.ReadFile("../input.txt")
	if err != nil {
		panic(err)
	}
	fmt.Println("Go:", solve(string(input)))
}
