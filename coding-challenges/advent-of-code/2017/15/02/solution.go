package main

import (
	"fmt"
	day "github.com/natalie-o-perret/coding-challenges/advent-of-code/2017/15/nativego"
	"os"
)

func main() {
	if day.Judge(65, 8921, 5, 1, 1) != 1 || day.Judge(65, 8921, 1056, 4, 8) != 1 {
		panic("self-check")
	}
	data, err := os.ReadFile("../input.txt")
	if err != nil {
		panic(err)
	}
	fmt.Println("Go:", day.Solve(string(data), 2))
}
