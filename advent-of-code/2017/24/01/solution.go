package main

import (
	"fmt"
	day24 "github.com/natalie-o-perret/coding-challenges/advent-of-code/2017/24/native"
	"os"
)

func main() {
	func() {
		defer func() {
			if recover() != "Bridge strength overflow" {
				panic("Expected visible strength overflow")
			}
		}()
		day24.Bridges("0/9223372036854775807\n9223372036854775807/1")
	}()
	disconnectedA, disconnectedB := day24.Bridges("1/9223372036854775807")
	if disconnectedA != 0 || disconnectedB != 0 {
		panic("Disconnected component test")
	}
	a, b := day24.Bridges("0/1\n0/1\n1/1")
	if a != 4 || b != 4 {
		panic("Duplicate test")
	}
	a, b = day24.Bridges("0/9\n0/1\n1/1")
	if a != 9 || b != 3 {
		panic("Longest test")
	}
	source, e := os.ReadFile("../input.txt")
	if e != nil {
		panic(e)
	}
	a, _ = day24.Bridges(string(source))
	fmt.Println("Go:", a)
}
