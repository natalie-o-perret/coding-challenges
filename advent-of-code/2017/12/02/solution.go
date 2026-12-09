package main

import (
	"fmt"
	day "github.com/natalie-o-perret/coding-challenges/advent-of-code/2017/12/nativego"
	"os"
)

func main() {
	if day.Solve("0 <-> 2\n1 <-> 1\n2 <-> 0", 2) != 2 || day.Solve("0 <-> 0", 2) != 1 {
		panic("self-check")
	}
	data, err := os.ReadFile("../input.txt")
	if err != nil {
		panic(err)
	}
	fmt.Println("Go:", day.Solve(string(data), 2))
}
