package main

import (
	"fmt"
	s "github.com/natalie-o-perret/coding-challenges/advent-of-code/2024/23/solver"
	"os"
)

func main() {
	if s.Solve("a-b\nb-c\nc-a\nc-d", 2) != "a,b,c" {
		panic("assert")
	}
	b, e := os.ReadFile("../input.txt")
	if e != nil {
		panic(e)
	}
	fmt.Println("Go:", s.Solve(string(b), 2))
}
