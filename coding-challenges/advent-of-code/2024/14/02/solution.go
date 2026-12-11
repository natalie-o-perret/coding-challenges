package main

import (
	"fmt"
	"github.com/natalie-o-perret/coding-challenges/advent-of-code/2024/14/robots"
	"os"
)

func main() {
	if robots.Solve("p=0,0 v=1,0\np=15,0 v=-1,0", true, 101, 103) != 7 {
		panic("Assertion failed")
	}
	b, e := os.ReadFile("../input.txt")
	if e != nil {
		panic(e)
	}
	fmt.Println("Go:", robots.Solve(string(b), true, 101, 103))
}
