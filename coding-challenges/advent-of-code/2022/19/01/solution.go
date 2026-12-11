package main

import (
	"fmt"
	day "github.com/natalie-o-perret/coding-challenges/advent-of-code/2022/19"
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
	if day.Solve(read("../example.txt"), 1) != "276" || day.Geodes([4][3]int{{1, 0, 0}, {1, 0, 0}, {1, 1, 0}, {1, 0, 1}}, 7) != 1 {
		panic("robot example")
	}
	fmt.Println("Go: " + day.Solve(read("../input.txt"), 1))
}
