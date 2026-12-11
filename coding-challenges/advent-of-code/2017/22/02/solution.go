package main

import (
	"fmt"
	day22 "github.com/natalie-o-perret/coding-challenges/advent-of-code/2017/22/native"
	"os"
)

func main() {
	if day22.Infect("..#\n#..\n...", 7, false) != 5 || day22.Infect("..#\n#..\n...", 100, true) != 26 {
		panic("Virus test")
	}
	source, e := os.ReadFile("../input.txt")
	if e != nil {
		panic(e)
	}
	fmt.Println("Go:", day22.Infect(string(source), 10000000, true))
}
