package main

import (
	"fmt"
	"github.com/natalie-o-perret/coding-challenges/advent-of-code/2019/24/native"
	"os"
)

func main() {
	solver.Checks()
	text, err := os.ReadFile("../input.txt")
	if err != nil {
		panic(err)
	}
	fmt.Printf("Go: %v\n", solver.Answer(string(text), false))
}
