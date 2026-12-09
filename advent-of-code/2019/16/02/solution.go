package main

import (
	"fmt"
	"github.com/natalie-o-perret/coding-challenges/advent-of-code/2019/16/solver"
	"os"
)

func main() {
	solver.SelfTest()
	text, err := os.ReadFile("../input.txt")
	if err != nil {
		panic(err)
	}
	fmt.Println("Go: " + solver.Solve(string(text), 2))
}
