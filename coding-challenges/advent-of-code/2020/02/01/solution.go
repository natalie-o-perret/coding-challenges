package main

import (
	"fmt"
	day "github.com/natalie-o-perret/coding-challenges/advent-of-code/2020/02"
	"os"
)

func main() {
	if day.Solve("1-3 a: abcde\n1-3 b: cdefg\n2-9 c: ccccccccc", 1) != 2 {
		panic("password assertion")
	}
	data, e := os.ReadFile("../input.txt")
	if e != nil {
		panic(e)
	}
	fmt.Printf("Go: %d\n", day.Solve(string(data), 1))
}
