package main

import (
	"fmt"
	day "github.com/natalie-o-perret/coding-challenges/advent-of-code/2022/20"
	"os"
)

func read(p string) string {
	b, e := os.ReadFile(p)
	if e != nil {
		panic(e)
	}
	return string(b)
}
func main() {
	if day.Solve(read("../example.txt"), 2) != "1623178306" {
		panic("decryption example")
	}
	fmt.Println("Go: " + day.Solve(read("../input.txt"), 2))
}
