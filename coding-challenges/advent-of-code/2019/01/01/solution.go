package main

import (
	"fmt"
	puzzle "github.com/natalie-o-perret/coding-challenges/advent-of-code/2019/01"
	"os"
)

func main() {
	if !puzzle.Check() {
		panic("self-test failed")
	}
	input, err := os.ReadFile("../input.txt")
	if err != nil {
		panic(err)
	}
	fmt.Printf("Go: %v\n", puzzle.Solve(string(input), 1))
}
