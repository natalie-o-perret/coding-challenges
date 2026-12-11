package main

import (
	"fmt"
	"github.com/natalie-o-perret/coding-challenges/advent-of-code/2018/12/solver"
	"os"
)

func main() {
	solver.Checks()
	text, err := os.ReadFile("../input.txt")
	if err != nil {
		panic(err)
	}
	state, rules := solver.Parse(string(text))
	fmt.Printf("Go: %d\n", solver.Grow(state, rules, 50000000000))
}
