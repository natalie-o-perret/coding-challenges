package main

import (
	"encoding/hex"
	"fmt"
	common "github.com/natalie-o-perret/coding-challenges/advent-of-code/2017/common"
	"os"
	"strings"
)

func solve(source string) string {
	return hex.EncodeToString(common.KnotHash(strings.TrimRight(source, "\r\n")))
}
func main() {
	if solve("") != "a2582a3a0e66e6e86e3812dcb672a272" || solve("1,2,3\n") != "3efbe78a8d82f29979031a4aa0b16a9d" {
		panic("self-check")
	}
	data, e := os.ReadFile("../input.txt")
	if e != nil {
		panic(e)
	}
	fmt.Println("Go:", solve(string(data)))
}
