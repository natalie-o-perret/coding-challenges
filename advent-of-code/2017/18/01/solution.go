package main

import (
	"fmt"
	vm "github.com/natalie-o-perret/coding-challenges/advent-of-code/2017/common"
	"os"
)

func main() {
	if vm.Recover("set a 1\nadd a 2\nmul a a\nmod a 5\nsnd a\nset a 0\nrcv a\njgz a -1\nset a 1\njgz a -2") != 4 || vm.Duet("snd 1\nsnd 2\nsnd p\nrcv a\nrcv b\nrcv c\nrcv d") != 3 {
		panic("VM test")
	}
	source, e := os.ReadFile("../input.txt")
	if e != nil {
		panic(e)
	}
	fmt.Println("Go:", vm.Recover(string(source)))
}
