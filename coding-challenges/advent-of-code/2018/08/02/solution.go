package main

import (
	"fmt"
	"github.com/natalie-o-perret/coding-challenges/advent-of-code/2018/08/tree"
	"os"
)

func main() {
	tree.Checks()
	input, err := os.ReadFile("../input.txt")
	if err != nil {
		panic(err)
	}
	_, answer, err := tree.Solve(string(input))
	if err != nil {
		panic(err)
	}
	fmt.Println("Go:", answer)
}
