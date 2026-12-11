package main

import (
	"fmt"
	s "github.com/natalie-o-perret/coding-challenges/advent-of-code/2024/18/solver"
	"os"
)

func main() {
	if s.Solve("1,0\n1,1\n1,2", 2, 3, 0) != "1,2" || s.Solve("0,0", 2, 3, 0) != "0,0" {
		panic("assert")
	}
	b, e := os.ReadFile("../input.txt")
	if e != nil {
		panic(e)
	}
	fmt.Println("Go:", s.Solve(string(b), 2, 71, 1024))
}
