package main

import (
	"fmt"
	"github.com/natalie-o-perret/coding-challenges/advent-of-code/2024/14/robots"
	"os"
)

func main() {
	if robots.Solve("p=0,0 v=0,0", false, 101, 103) != 0 {
		panic("Assertion failed")
	}
	b, e := os.ReadFile("../input.txt")
	if e != nil {
		panic(e)
	}
	fmt.Println("Go:", robots.Solve(string(b), false, 101, 103))
}
