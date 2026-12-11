package main

import (
	"fmt"
	day "github.com/natalie-o-perret/coding-challenges/advent-of-code/2017/09/nativego"
	"os"
)

func main() {
	if day.Solve("{{<ab>},{<ab>},{<ab>},{<ab>}}", 2) != 8 || day.Solve("<{o\"i!a,<{i<a>", 2) != 10 {
		panic("self-check")
	}
	data, err := os.ReadFile("../input.txt")
	if err != nil {
		panic(err)
	}
	fmt.Println("Go:", day.Solve(string(data), 2))
}
