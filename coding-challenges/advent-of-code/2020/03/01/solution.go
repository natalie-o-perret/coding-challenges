package main

import (
	"fmt"
	day "github.com/natalie-o-perret/coding-challenges/advent-of-code/2020/03"
	"os"
)

func main() {
	if day.Solve("#..\n###\n###\n###\n###", 1) != 4 {
		panic("slope assertion")
	}
	data, e := os.ReadFile("../input.txt")
	if e != nil {
		panic(e)
	}
	fmt.Printf("Go: %d\n", day.Solve(string(data), 1))
}
