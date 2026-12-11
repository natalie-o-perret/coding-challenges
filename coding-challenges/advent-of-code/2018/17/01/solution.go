package main

import (
	"fmt"
	puzzle "github.com/natalie-o-perret/coding-challenges/advent-of-code/2018/17"
	"os"
)

func solve(source string) int { a, _ := puzzle.Solve(source); return a }
func main() {
	puzzle.Check()
	b, e := os.ReadFile("../input.txt")
	if e != nil {
		panic(e)
	}
	fmt.Printf("Go: %d\n", solve(string(b)))
}
