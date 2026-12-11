package main

import (
	"fmt"
	aoc2016 "github.com/natalie-o-perret/coding-challenges/advent-of-code/2016/common"
	"os"
	"path/filepath"
)

func main() {
	if aoc2016.AssembunnySolve("cpy 41 a\ninc a\ninc a\ndec a\njnz a 2\ndec a", 0) != 42 || aoc2016.AssembunnySolve("cpy c a", 1) != 1 {
		panic("Assertion failed")
	}
	text, err := os.ReadFile("../input.txt")
	if err != nil {
		panic(err)
	}
	cwd, err := os.Getwd()
	if err != nil {
		panic(err)
	}
	c := int64(0)
	if filepath.Base(cwd) == "02" {
		c = 1
	}
	fmt.Println("Go:", aoc2016.AssembunnySolve(string(text), c))
}
