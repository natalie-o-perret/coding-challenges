package main

import (
	"fmt"
	"github.com/natalie-o-perret/coding-challenges/advent-of-code/2024/09/disk"
	"os"
)

func main() {
	if disk.Solve("2333133121414131402", false) != 1928 || disk.Solve("12023", true) != 12 {
		panic("Assertion failed")
	}
	b, e := os.ReadFile("../input.txt")
	if e != nil {
		panic(e)
	}
	fmt.Println("Go:", disk.Solve(string(b), false))
}
