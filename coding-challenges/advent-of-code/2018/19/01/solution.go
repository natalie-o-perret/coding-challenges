package main

import (
	"fmt"
	"github.com/natalie-o-perret/coding-challenges/advent-of-code/2018/device"
	"os"
)

func solve(source string) int64 { return device.Solve(source, 19, 1) }
func main() {
	device.SelfTest()
	input, err := os.ReadFile("../input.txt")
	if err != nil {
		panic(err)
	}
	fmt.Printf("Go: %d\n", solve(string(input)))
}
