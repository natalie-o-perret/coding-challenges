package main

import (
	"fmt"
	day "github.com/natalie-o-perret/coding-challenges/advent-of-code/2017/14/nativego"
	"os"
)

func main() {
	if day.RegionCount([]int{0, 1, 129, 258}) != 2 || day.RegionCount([]int{127, 128}) != 2 || day.Solve("flqrgnkx", 2) != 1242 {
		panic("self-check")
	}
	data, err := os.ReadFile("../input.txt")
	if err != nil {
		panic(err)
	}
	fmt.Println("Go:", day.Solve(string(data), 2))
}
