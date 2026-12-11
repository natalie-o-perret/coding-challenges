package main

import (
	"fmt"
	"github.com/natalie-o-perret/coding-challenges/advent-of-code/2020/20/jigsaw"
	"os"
)

func waterRoughness(source string) string { return jigsaw.Solve(source, 2) }

func main() {
	jigsaw.Check()
	source, err := os.ReadFile("../input.txt")
	if err != nil {
		panic(err)
	}
	fmt.Println("Go:", waterRoughness(string(source)))
}
