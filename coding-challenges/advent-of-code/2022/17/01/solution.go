package main

import (
	"fmt"
	day "github.com/natalie-o-perret/coding-challenges/advent-of-code/2022/17"
	"os"
)

func read(p string) string {
	b, e := os.ReadFile(p)
	if e != nil {
		panic(e)
	}
	return string(b)
}
func main() {
	if day.Tower("<", 1000) != 2200 || day.Tower(">", 1000) != 2600 {
		panic("uniform jet short runs")
	}
	if day.Solve(read("../example.txt"), 1) != "3068" {
		panic("tower example")
	}
	fmt.Println("Go: " + day.Solve(read("../input.txt"), 1))
}
