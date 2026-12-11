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
	_, answer, err := steps.Solve(string(input), 5, 60)
	if err != nil {
		panic(err)
	}
	fmt.Println("Go:", answer)
}
