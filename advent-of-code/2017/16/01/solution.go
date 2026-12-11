package main

import (
	"fmt"
	day "github.com/natalie-o-perret/coding-challenges/advent-of-code/2017/16/nativego"
	"os"
)

func main() {
	if day.Dance("s1,x3/4,pe/b", 5, 1) != "baedc" || day.Dance("s1,x3/4,pe/b", 5, 2) != "ceadb" || day.Dance("s1,x3/4,pe/b", 5, 1000000000) != "abcde" {
		panic("self-check")
	}
	data, err := os.ReadFile("../input.txt")
	if err != nil {
		panic(err)
	}
	fmt.Println("Go:", day.Solve(string(data), 1))
}
