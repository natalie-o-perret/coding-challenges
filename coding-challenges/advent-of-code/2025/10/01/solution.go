package main

import (
	"fmt"
	"github.com/natalie-o-perret/coding-challenges/advent-of-code/2025/10/solver"
	"os"
)

func main() {
	solver.SelfTest()
	input, err := os.ReadFile("../input.txt")
	if err != nil {
		panic(err)
	}
	fmt.Printf("Go: %d\n", solver.Solve(string(input), false))
}
