package main

import (
	"fmt"
	day "github.com/natalie-o-perret/coding-challenges/advent-of-code/2020/07"
	"os"
)

func main() {
	if day.Solve("shiny gold bags contain 2 dark red bags.\ndark red bags contain 3 muted blue bags.\nmuted blue bags contain no other bags.\nbright white bags contain 1 shiny gold bag.", 2) != 8 {
		panic("bag assertion")
	}
	data, e := os.ReadFile("../input.txt")
	if e != nil {
		panic(e)
	}
	fmt.Printf("Go: %d\n", day.Solve(string(data), 2))
}
