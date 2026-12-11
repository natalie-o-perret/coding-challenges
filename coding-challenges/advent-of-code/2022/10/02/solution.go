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
	if day.Solve(read("../example.txt"), 2) != "#####." || day.Solve(strings.Repeat("noop\n", 41), 2) != "###"+strings.Repeat(".", 37)+"\n#" {
		panic("CRT example")
	}
	fmt.Println("Go: " + day.Solve(read("../input.txt"), 2))
}
