package main

import (
	"fmt"
	s "github.com/natalie-o-perret/coding-challenges/advent-of-code/2024/23/solver"
	"os"
)

func main() {
	if s.Solve("ta-a\na-b\nb-ta", 1) != "1" {
		panic("assert")
	}
	b, e := os.ReadFile("../input.txt")
	if e != nil {
		panic(e)
	}
	fmt.Println("Go:", s.Solve(string(b), 1))
}
