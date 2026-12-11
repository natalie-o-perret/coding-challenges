package main

import (
	"fmt"
	"github.com/natalie-o-perret/coding-challenges/advent-of-code/2024/15/warehouse"
	"os"
)

func main() {
	if warehouse.Solve("#####\n#@O.#\n#####\n\n>>", true) != 105 || warehouse.Solve("#####\n#.#.#\n#.O.#\n#.@.#\n#####\n\n^", true) != 204 {
		panic("Assertion failed")
	}
	b, e := os.ReadFile("../input.txt")
	if e != nil {
		panic(e)
	}
	fmt.Println("Go:", warehouse.Solve(string(b), true))
}
