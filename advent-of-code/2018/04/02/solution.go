package main

import (
	"fmt"
	g "github.com/natalie-o-perret/coding-challenges/advent-of-code/2018/04/guards"
	"os"
)

func main() {
	if g.Solve(g.Sample, 2) != 792 || g.Solve("[1518-01-01 00:00] Guard #1 begins shift", 2) != 0 {
		panic("assertion")
	}
	b, e := os.ReadFile("../input.txt")
	if e != nil {
		panic(e)
	}
	fmt.Println("Go:", g.Solve(string(b), 2))
}
