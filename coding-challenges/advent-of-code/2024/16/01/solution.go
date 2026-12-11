package main

import (
	"fmt"
	"github.com/natalie-o-perret/coding-challenges/advent-of-code/2024/16/maze"
	"os"
)

func main() {
	if maze.Solve("#####\n#S.E#\n#####", false) != 2 || maze.Solve("#####\n#E.S#\n#####", false) != 2002 || maze.Solve("#####\r\n#S.E#\r\n#####\r\n", false) != 2 {
		panic("Assertion failed")
	}
	b, e := os.ReadFile("../input.txt")
	if e != nil {
		panic(e)
	}
	fmt.Println("Go:", maze.Solve(string(b), false))
}
