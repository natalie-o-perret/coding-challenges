package main

import (
	"fmt"
	s "github.com/natalie-o-perret/coding-challenges/advent-of-code/2024/19/solver"
	"os"
)

func main() {
	if s.Solve("a, aa\n\naaa\nb", 1) != 1 {
		panic("assert")
	}
	b, e := os.ReadFile("../input.txt")
	if e != nil {
		panic(e)
	}
	fmt.Println("Go:", s.Solve(string(b), 1))
}
