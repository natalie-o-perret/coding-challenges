package main

import (
	"fmt"
	"github.com/natalie-o-perret/coding-challenges/advent-of-code/2024/16/maze"
	"os"
)

func main() {
	if maze.Solve("#######\n#.....#\n#S#.#E#\n#.....#\n#######", true) != 12 || maze.Solve("#####\r\n#S.E#\r\n#####\r\n", true) != 3 {
		panic("Assertion failed")
	}
	b, e := os.ReadFile("../input.txt")
	if e != nil {
		panic(e)
	}
	fmt.Println("Go:", maze.Solve(string(b), true))
}
