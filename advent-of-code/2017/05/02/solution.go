package main

import (
	"fmt"
	"os"
	"strconv"
	"strings"
)

func checkedAdd(a, b int64) int64 {
	if (b > 0 && a > (1<<63-1)-b) || (b < 0 && a < (-1<<63)-b) {
		panic("integer overflow")
	}
	return a + b
}
func number(s string) int64 {
	n, err := strconv.ParseInt(s, 10, 64)
	if err != nil {
		panic(err)
	}
	return n
}
func solve(source string, part int) string {
	jumps := []int64{}
	for _, s := range strings.Fields(source) {
		jumps = append(jumps, number(s))
	}
	position, steps := int64(0), int64(0)
	for position >= 0 && position < int64(len(jumps)) {
		offset := jumps[position]
		if part == 2 && offset >= 3 {
			jumps[position]--
		} else {
			jumps[position] = checkedAdd(jumps[position], 1)
		}
		position = checkedAdd(position, offset)
		steps++
	}
	return strconv.FormatInt(steps, 10)
}
func main() {
	if solve("-1", 2) != "1" {
		panic("edge case failed")
	}
	if solve("0\n3\n0\n1\n-3", 2) != "10" {
		panic("sample failed")
	}
	data, err := os.ReadFile("../input.txt")
	if err != nil {
		panic(err)
	}
	fmt.Println("Go:", solve(string(data), 2))
}
