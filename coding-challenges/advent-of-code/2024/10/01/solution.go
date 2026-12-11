package main

import (
	"fmt"
	"github.com/natalie-o-perret/coding-challenges/advent-of-code/2024/10/trails"
	"os"
)

func main() {
	if trails.Solve("0123456789", false) != 1 || trails.Solve("000", true) != 0 || trails.Solve("0123456789\r\n0123456789\r\n", false) != 2 {
		panic("Assertion failed")
	}
	b, e := os.ReadFile("../input.txt")
	if e != nil {
		panic(e)
	}
	fmt.Println("Go:", trails.Solve(string(b), false))
}
