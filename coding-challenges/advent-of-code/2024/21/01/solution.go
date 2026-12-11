package main

import (
	"fmt"
	s "github.com/natalie-o-perret/coding-challenges/advent-of-code/2024/21/solver"
	"os"
)

func main() {
	if s.Solve("029A", 2) != 1972 || s.Solve("029A\n980A\n179A\n456A\n379A", 2) != 126384 {
		panic("assert")
	}
	b, e := os.ReadFile("../input.txt")
	if e != nil {
		panic(e)
	}
	fmt.Println("Go:", s.Solve(string(b), 2))
}
