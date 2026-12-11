package main

import (
	"fmt"
	day "github.com/natalie-o-perret/coding-challenges/advent-of-code/2020/08"
	"os"
)

func main() {
	if day.Solve("jmp +0\nacc +4", 1) != 0 {
		panic("loop assertion")
	}
	data, e := os.ReadFile("../input.txt")
	if e != nil {
		panic(e)
	}
	fmt.Printf("Go: %d\n", day.Solve(string(data), 1))
}
