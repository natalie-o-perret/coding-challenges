package main

import (
	"fmt"
	s "github.com/natalie-o-perret/coding-challenges/advent-of-code/2024/17/solver"
	"os"
	"slices"
)

func main() {
	if !slices.Equal(s.Run([]int{3, 3, 0, 5, 4, 3, 6, 0}, 1, 0, 0, 20), []int{1}) || !slices.Equal(s.Run([]int{0, 1, 5, 4, 3, 0}, 729, 0, 0, 20), []int{4, 6, 3, 5, 6, 3, 5, 2, 1, 0}) || !slices.Equal(s.Run([]int{6, 1, 7, 2, 4, 0, 1, 3, 2, 5, 5, 5}, 20, 0, 0, 20), []int{4}) || s.Run([]int{3, 0}, 1, 0, 0, 20) != nil {
		panic("assert")
	}
	b, e := os.ReadFile("../input.txt")
	if e != nil {
		panic(e)
	}
	fmt.Println("Go:", s.Solve(string(b), 1))
}
