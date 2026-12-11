package main

import (
	"fmt"
	solver "github.com/natalie-o-perret/coding-challenges/advent-of-code/2020/19/go"
	"os"
)

func main() {
	solver.Check()
	source, err := os.ReadFile("../input.txt")
	if err != nil {
		panic(err)
	}
	fmt.Println("Go: " + solver.Solve(string(source), 1))
}
