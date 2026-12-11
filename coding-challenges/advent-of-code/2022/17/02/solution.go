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
	if day.Tower("<", 1000000000000) != 2200000000000 || day.Tower(">", 1000000000000) != 2600000000000 {
		panic("certified uniform cycles")
	}
	if day.Solve(read("../example.txt"), 2) != "1514285714288" {
		panic("tower cycle example")
	}
	fmt.Println("Go: " + day.Solve(read("../input.txt"), 2))
}
