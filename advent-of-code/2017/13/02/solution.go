package main

import (
	"fmt"
	day "github.com/natalie-o-perret/coding-challenges/advent-of-code/2017/13/nativego"
	"os"
)

func main() {
	if day.Solve("0: 3\n1: 2\n4: 4\n6: 4", 2) != 10 || day.Solve("1: 1", 2) != -1 || day.Solve("0: 2\n1: 2", 2) != -1 {
		panic("self-check")
	}
	data, err := os.ReadFile("../input.txt")
	if err != nil {
		panic(err)
	}
	fmt.Println("Go:", day.Solve(string(data), 2))
}
