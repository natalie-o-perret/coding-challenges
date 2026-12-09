package main

import (
	"fmt"
	s "github.com/natalie-o-perret/coding-challenges/advent-of-code/2024/22/solver"
	"os"
)

func main() {
	if s.Solve("1\n2\n3\n2024", 2) != 23 {
		panic("assert")
	}
	b, e := os.ReadFile("../input.txt")
	if e != nil {
		panic(e)
	}
	fmt.Println("Go:", s.Solve(string(b), 2))
}
