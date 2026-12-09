package main

import (
	"fmt"
	day "github.com/natalie-o-perret/coding-challenges/advent-of-code/2022/25"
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
	if day.Solve(read("../example.txt"), 1) != "2=-1=0" || day.Solve("=\n", 1) != "=" {
		panic("SNAFU example")
	}
	fmt.Println("Go: " + day.Solve(read("../input.txt"), 1))
}
