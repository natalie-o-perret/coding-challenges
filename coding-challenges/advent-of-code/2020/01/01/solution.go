package main

import (
	"fmt"
	day "github.com/natalie-o-perret/coding-challenges/advent-of-code/2020/01"
	"os"
)

func main() {
	if day.Solve("1010\n1010\n1000\n500\n520", 1) != 1020100 || day.Solve("1010\n1010\n1000\n500\n520", 2) != 260000000 {
		panic("expense assertion")
	}
	data, e := os.ReadFile("../input.txt")
	if e != nil {
		panic(e)
	}
	fmt.Printf("Go: %d\n", day.Solve(string(data), 1))
}
