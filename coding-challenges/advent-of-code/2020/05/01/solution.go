package main

import (
	"fmt"
	day "github.com/natalie-o-perret/coding-challenges/advent-of-code/2020/05"
	"os"
)

func main() {
	if day.Solve("BFFFBBFRRR\nFFFBBBFRRR\nBBFFBBFRLL", 1) != 820 {
		panic("seat assertion")
	}
	data, e := os.ReadFile("../input.txt")
	if e != nil {
		panic(e)
	}
	fmt.Printf("Go: %d\n", day.Solve(string(data), 1))
}
