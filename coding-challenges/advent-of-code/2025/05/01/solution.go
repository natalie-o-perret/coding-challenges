package main

import (
	"fmt"
	"math/big"
	"os"
	"strings"
)

func number(s string) *big.Int {
	if s == "" {
		panic("empty ID")
	}
	for _, c := range s {
		if c < '0' || c > '9' {
			panic("invalid ID")
		}
	}
	n, ok := new(big.Int).SetString(s, 10)
	if !ok {
		panic("invalid ID")
	}
	return n
}

func solve(source string) int {
	sections := strings.Split(strings.TrimSpace(strings.ReplaceAll(source, "\r\n", "\n")), "\n\n")
	if len(sections) != 2 {
		panic("expected ranges and IDs")
	}
	ranges := [][2]*big.Int{}
	for _, line := range strings.Split(sections[0], "\n") {
		parts := strings.Split(line, "-")
		if len(parts) != 2 {
			panic("invalid range")
		}
		low, high := number(parts[0]), number(parts[1])
		if low.Cmp(high) > 0 {
			panic("reversed range")
		}
		ranges = append(ranges, [2]*big.Int{low, high})
	}
	total := 0
	for _, line := range strings.Split(sections[1], "\n") {
		id := number(line)
		for _, r := range ranges {
			if r[0].Cmp(id) <= 0 && id.Cmp(r[1]) <= 0 {
				total++
				break
			}
		}
	}
	return total
}

func main() {
	if solve("2-4\n4-6\n9-9\n\n1\n2\n6\n9\n") != 3 || solve("0-0\n\n0\n0\n1\n") != 2 {
		panic("assertion failed")
	}
	source, err := os.ReadFile("../input.txt")
	if err != nil {
		panic(err)
	}
	fmt.Printf("Go: %d\n", solve(string(source)))
}
