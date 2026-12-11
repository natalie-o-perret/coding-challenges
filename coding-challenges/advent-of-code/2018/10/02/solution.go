package main

import (
	"fmt"
	"github.com/natalie-o-perret/coding-challenges/advent-of-code/2018/10/solver"
	"os"
)

func main() {
	solver.Checks()
	text, err := os.ReadFile("../input.txt")
	if err != nil {
		panic(err)
	}
	fmt.Printf("Go: %d\n", solver.Alignment(solver.Parse(string(text))))
}
