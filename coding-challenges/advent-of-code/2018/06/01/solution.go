package main

import (
	"fmt"
	c "github.com/natalie-o-perret/coding-challenges/advent-of-code/2018/06/coordinates"
	"os"
)

func main() {
	if c.Solve("1, 1\n1, 6\n8, 3\n3, 4\n5, 5\n8, 9", 1, 10000) != 17 || c.Solve("0,0", 1, 10000) != 0 {
		panic("assertion")
	}
	b, e := os.ReadFile("../input.txt")
	if e != nil {
		panic(e)
	}
	fmt.Println("Go:", c.Solve(string(b), 1, 10000))
}
