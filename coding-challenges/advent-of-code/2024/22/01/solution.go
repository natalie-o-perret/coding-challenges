package main

import (
	"fmt"
	s "github.com/natalie-o-perret/coding-challenges/advent-of-code/2024/22/solver"
	"os"
)

func main() {
	if s.Step(123) != 15887950 || s.Solve("1\n10\n100\n2024", 1) != 37327623 {
		panic("assert")
	}
	b, e := os.ReadFile("../input.txt")
	if e != nil {
		panic(e)
	}
	fmt.Println("Go:", s.Solve(string(b), 1))
}
