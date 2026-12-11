package main

import (
	"fmt"
	wires "github.com/natalie-o-perret/coding-challenges/advent-of-code/2024/24"
	"os"
)

func solve(source string) string {
	values, gates := wires.Parse(source)
	return wires.Evaluate(values, gates)
}

func main() {
	wires.SelfTest()
	input, err := os.ReadFile("../input.txt")
	if err != nil {
		panic(err)
	}
	fmt.Printf("Go: %s\n", solve(string(input)))
}
