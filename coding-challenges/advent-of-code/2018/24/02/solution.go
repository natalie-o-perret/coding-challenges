package main

import (
	"fmt"
	"github.com/natalie-o-perret/coding-challenges/advent-of-code/2018/24/battle"
	"os"
)

func solve(source string) int64 { return battle.MinimumWinningBoost(battle.Parse(source)) }
func main() {
	battle.Check()
	b, e := os.ReadFile("../input.txt")
	if e != nil {
		panic(e)
	}
	fmt.Printf("Go: %d\n", solve(string(b)))
}
