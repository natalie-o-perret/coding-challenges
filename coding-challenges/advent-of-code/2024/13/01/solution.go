package main

import (
	"fmt"
	"github.com/natalie-o-perret/coding-challenges/advent-of-code/2024/13/claw"
	"os"
)

func main() {
	if claw.Solve("Button A: X+2, Y+2\nButton B: X+1, Y+1\nPrize: X=4, Y=4", false).String() != "4" {
		panic("Assertion failed")
	}
	b, e := os.ReadFile("../input.txt")
	if e != nil {
		panic(e)
	}
	fmt.Println("Go:", claw.Solve(string(b), false))
}
