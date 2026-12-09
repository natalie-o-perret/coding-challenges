package main

import (
	"fmt"
	"github.com/natalie-o-perret/coding-challenges/advent-of-code/2024/13/claw"
	"os"
)

func main() {
	if claw.Solve("Button A: X+1, Y+0\nButton B: X+0, Y+1\nPrize: X=2, Y=3", true).String() != "40000000000009" {
		panic("Assertion failed")
	}
	b, e := os.ReadFile("../input.txt")
	if e != nil {
		panic(e)
	}
	fmt.Println("Go:", claw.Solve(string(b), true))
}
