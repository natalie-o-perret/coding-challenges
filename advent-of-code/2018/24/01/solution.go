package main

import (
	"fmt"
	"github.com/natalie-o-perret/coding-challenges/advent-of-code/2018/24/battle"
	"os"
)

func solve(source string) int64 {
	winner, n := battle.Fight(battle.Parse(source), 0)
	if winner < 0 {
		panic("Stalemate has no winning army")
	}
	return n
}
func main() {
	battle.Check()
	b, e := os.ReadFile("../input.txt")
	if e != nil {
		panic(e)
	}
	fmt.Printf("Go: %d\n", solve(string(b)))
}
