package main

import (
	"fmt"
	"github.com/natalie-o-perret/coding-challenges/advent-of-code/2019/20/native"
	"os"
)

func main() {
	solver.Checks()
	input, err := os.ReadFile("../input.txt")
	if err != nil {
		panic(err)
	}
	fmt.Printf("Go: %d\n", solver.Answer(string(input), false))
}
