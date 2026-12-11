package main

import (
	"fmt"
	"github.com/natalie-o-perret/coding-challenges/advent-of-code/2024/11/pebbles"
	"os"
)

func main() {
	if pebbles.Solve("125 17", 25).String() != "55312" || pebbles.Solve("1000", 1).String() != "2" {
		panic("Assertion failed")
	}
	b, e := os.ReadFile("../input.txt")
	if e != nil {
		panic(e)
	}
	fmt.Println("Go:", pebbles.Solve(string(b), 25))
}
