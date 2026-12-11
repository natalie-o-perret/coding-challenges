package main

import (
	"fmt"
	day "github.com/natalie-o-perret/coding-challenges/advent-of-code/2017/11/nativego"
	"os"
)

func main() {
	if day.Solve("ne,ne,sw,sw", 1) != 0 || day.Solve("se,sw,se,sw,sw", 1) != 3 {
		panic("self-check")
	}
	data, err := os.ReadFile("../input.txt")
	if err != nil {
		panic(err)
	}
	fmt.Println("Go:", day.Solve(string(data), 1))
}
