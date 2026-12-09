package main

import (
	"fmt"
	"github.com/natalie-o-perret/coding-challenges/advent-of-code/2020/15/solver"
	"os"
)

func main() {
	solver.Check()
	input, e := os.ReadFile("../input.txt")
	if e != nil {
		panic(e)
	}
	fmt.Println("Go:", solver.Solve(string(input), 30000000))
}
