package main

import (
	"fmt"
	"github.com/natalie-o-perret/coding-challenges/advent-of-code/2024/12/garden"
	"os"
)

func main() {
	if garden.Solve("AAAA\nBBCD\nBBCC\nEEEC", true) != 80 || garden.Solve("AAA\nABA\nAAA", true) != 68 || garden.Solve("A\r\nA\r\n", true) != 8 {
		panic("Assertion failed")
	}
	b, e := os.ReadFile("../input.txt")
	if e != nil {
		panic(e)
	}
	fmt.Println("Go:", garden.Solve(string(b), true))
}
