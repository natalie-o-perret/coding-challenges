package main

import (
	"fmt"
	day "github.com/natalie-o-perret/coding-challenges/advent-of-code/2020/08"
	"os"
)

func main() {
	if day.Solve("nop +0\nnop +9223372036854775807\njmp -1", 2) != 0 {
		panic("overflowing trial repair assertion")
	}
	if day.Solve("jmp +0\nacc +4", 2) != 4 || day.Solve("nop +0\nacc +3\njmp -1\nacc +7", 2) != 10 {
		panic("repair assertion")
	}
	data, e := os.ReadFile("../input.txt")
	if e != nil {
		panic(e)
	}
	fmt.Printf("Go: %d\n", day.Solve(string(data), 2))
}
