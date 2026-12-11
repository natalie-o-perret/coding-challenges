package main

import (
	"fmt"
	day "github.com/natalie-o-perret/coding-challenges/advent-of-code/2017/14/nativego"
	"os"
)

func main() {
	if day.Solve("flqrgnkx", 1) != 8108 {
		panic("self-check")
	}
	data, err := os.ReadFile("../input.txt")
	if err != nil {
		panic(err)
	}
	fmt.Println("Go:", day.Solve(string(data), 1))
}
