package main

import (
	"fmt"
	day "github.com/natalie-o-perret/coding-challenges/advent-of-code/2022/10"
	"os"
	"strings"
)

func read(p string) string {
	b, e := os.ReadFile(p)
	if e != nil {
		panic(e)
	}
	return string(b)
}
func main() {
	if day.Solve(strings.Repeat("noop\n", 300), 1) != "720" {
		panic("six signal samples")
	}
	if day.Solve(read("../example.txt"), 1) != "0" || day.Solve(strings.Repeat("noop\n", 20), 1) != "20" {
		panic("signal example")
	}
	fmt.Println("Go: " + day.Solve(read("../input.txt"), 1))
}
