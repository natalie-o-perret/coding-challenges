package main

import (
	"fmt"
	day "github.com/natalie-o-perret/coding-challenges/advent-of-code/2022/16"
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
	if day.Solve(read("../example.txt"), 1) != "1651" {
		panic("valve example")
	}
	fmt.Println("Go: " + day.Solve(read("../input.txt"), 1))
}
