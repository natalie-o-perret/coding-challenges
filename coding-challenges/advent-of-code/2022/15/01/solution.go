package main

import (
	"fmt"
	day "github.com/natalie-o-perret/coding-challenges/advent-of-code/2022/15"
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
	if day.Solve(read("../example.txt"), 1) != "11999999" || day.Coverage("Sensor at x=0, y=0: closest beacon is at x=2, y=0", 0) != 4 {
		panic("coverage example")
	}
	fmt.Println("Go: " + day.Solve(read("../input.txt"), 1))
}
