package main

import (
	"fmt"
	day19 "github.com/natalie-o-perret/coding-challenges/advent-of-code/2017/19/native"
	"os"
)

func main() {
	a, b := day19.Trace(" |\n A\n")
	if a != "A" || b != 2 {
		panic("Trace test")
	}
	source, err := os.ReadFile("../input.txt")
	if err != nil {
		panic(err)
	}
	a, _ = day19.Trace(string(source))
	fmt.Println("Go:", a)
}
