package main

import (
	"fmt"
	day21 "github.com/natalie-o-perret/coding-challenges/advent-of-code/2017/21/native"
	"os"
)

func main() {
	if day21.CountPixels("../.# => ##./#../...\n.#./..#/### => #..#/..../..../#..#", 2) != 12 {
		panic("Fractal test")
	}
	source, e := os.ReadFile("../input.txt")
	if e != nil {
		panic(e)
	}
	fmt.Println("Go:", day21.CountPixels(string(source), 18))
}
