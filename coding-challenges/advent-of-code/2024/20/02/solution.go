package main

import (
	"fmt"
	s "github.com/natalie-o-perret/coding-challenges/advent-of-code/2024/20/solver"
	"os"
)

func main() {
	if s.Solve("S#E.\n....\n....", 20, 2) != 1 {
		panic("assert")
	}
	b, e := os.ReadFile("../input.txt")
	if e != nil {
		panic(e)
	}
	fmt.Println("Go:", s.Solve(string(b), 20, 100))
}
