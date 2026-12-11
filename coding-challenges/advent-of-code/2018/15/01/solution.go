package main

import (
	"fmt"
	combat "github.com/natalie-o-perret/coding-challenges/advent-of-code/2018/15/combatgo"
	"os"
)

func main() {
	combat.Check()
	input, err := os.ReadFile("../input.txt")
	if err != nil {
		panic(err)
	}
	fmt.Printf("Go: %d\n", combat.Solve(string(input), false))
}
