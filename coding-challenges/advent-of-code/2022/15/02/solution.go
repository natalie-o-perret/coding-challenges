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
	if day.Solve(read("../example.txt"), 2) != "16000004000000" || day.Distress("Sensor at x=0, y=0: closest beacon is at x=3, y=0", 2) != 8000002 {
		panic("distress example")
	}
	fmt.Println("Go: " + day.Solve(read("../input.txt"), 2))
}
