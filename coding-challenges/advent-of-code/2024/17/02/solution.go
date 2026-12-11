package main

import (
	"fmt"
	s "github.com/natalie-o-perret/coding-challenges/advent-of-code/2024/17/solver"
	"os"
)

func main() {
	if s.LoopShift([]int{0, 3, 5, 4, 3, 0}) != 3 || s.LoopShift([]int{1, 0, 0, 3, 5, 4, 3, 0}) != 0 || s.Quine([]int{0, 3, 5, 4, 3, 0}, 0, 0) != 117440 {
		panic("assert")
	}
	b, e := os.ReadFile("../input.txt")
	if e != nil {
		panic(e)
	}
	fmt.Println("Go:", s.Solve(string(b), 2))
}
