package main

import (
	"fmt"
	"github.com/natalie-o-perret/coding-challenges/advent-of-code/2018/07/steps"
	"os"
)

func main() {
	steps.Checks()
	input, err := os.ReadFile("../input.txt")
	if err != nil {
		panic(err)
	}
	answer, _, err := steps.Solve(string(input), 1, 0)
	if err != nil {
		panic(err)
	}
	fmt.Println("Go:", answer)
}
