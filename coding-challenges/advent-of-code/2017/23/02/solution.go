package main

import (
	"fmt"
	vm "github.com/natalie-o-perret/coding-challenges/advent-of-code/2017/common"
	"os"
)

func main() {
	if vm.MulCount("set h 2\nmul h 3\nsub h -1") != 1 || vm.Coprocessor("set h 2\nmul h 3\nsub h -1") != 7 {
		panic("Coprocessor test")
	}
	source, e := os.ReadFile("../input.txt")
	if e != nil {
		panic(e)
	}
	fmt.Println("Go:", vm.Coprocessor(string(source)))
}
