package main

import (
	"fmt"
	day "github.com/natalie-o-perret/coding-challenges/advent-of-code/2020/06"
	"os"
)

func main() {
	if day.Solve("ab\nac\n\nb", 2) != 2 {
		panic("group assertion")
	}
	data, e := os.ReadFile("../input.txt")
	if e != nil {
		panic(e)
	}
	fmt.Printf("Go: %d\n", day.Solve(string(data), 2))
}
