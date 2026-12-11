package main

import (
	"fmt"
	common "github.com/natalie-o-perret/coding-challenges/advent-of-code/2017/common"
	"os"
	"strconv"
	"strings"
)

func solve(source string) int {
	lengths := []int{}
	for _, s := range strings.Split(strings.TrimRight(source, "\r\n"), ",") {
		n, e := strconv.Atoi(s)
		if e != nil || n < 0 || n > 256 {
			panic("invalid knot length")
		}
		lengths = append(lengths, n)
	}
	ring := common.Sparse(lengths, 256, 1)
	return ring[0] * ring[1]
}
func main() {
	ring := common.Sparse([]int{3, 4, 1, 5}, 5, 1)
	if ring[0] != 3 || ring[1] != 4 || solve("1,2,3") != 0 {
		panic("self-check")
	}
	data, e := os.ReadFile("../input.txt")
	if e != nil {
		panic(e)
	}
	fmt.Println("Go:", solve(string(data)))
}
