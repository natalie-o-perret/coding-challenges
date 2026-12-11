package main

import (
	"fmt"
	day "github.com/natalie-o-perret/coding-challenges/advent-of-code/2017/09/nativego"
	"os"
)

func main() {
	if day.Solve("{{<ab>},{<ab>},{<ab>},{<ab>}}", 1) != 9 || day.Solve("{{<!!>},{<!!>}}", 2) != 0 {
		panic("self-check")
	}
	data, err := os.ReadFile("../input.txt")
	if err != nil {
		panic(err)
	}
	fmt.Println("Go:", day.Solve(string(data), 1))
}
