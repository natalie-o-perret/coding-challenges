package main

import (
	"fmt"
	"math/big"
	"os"
	"sort"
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

func solve(source string) *big.Int {
	sections := strings.Split(strings.TrimSpace(strings.ReplaceAll(source, "\r\n", "\n")), "\n\n")
	if len(sections) != 2 {
		panic("expected ranges and IDs")
	}
	for _, line := range strings.Split(sections[1], "\n") {
		number(line)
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
	sort.Slice(ranges, func(i, j int) bool {
		c := ranges[i][0].Cmp(ranges[j][0])
		if c == 0 {
			return ranges[i][1].Cmp(ranges[j][1]) < 0
		}
		return c < 0
	})
	total, next, one := new(big.Int), new(big.Int), big.NewInt(1)
	for _, r := range ranges {
		start := r[0]
		if start.Cmp(next) < 0 {
			start = next
		}
		if start.Cmp(r[1]) <= 0 {
			total.Add(total, new(big.Int).Add(new(big.Int).Sub(r[1], start), one))
		}
		after := new(big.Int).Add(r[1], one)
		if after.Cmp(next) > 0 {
			next = after
		}
	}
	return total
}

func main() {
	if solve("2-4\n4-6\n9-9\n\n1\n2\n6\n9\n").String() != "6" || solve("0-0\n1-1\n0-1\n\n9\n").String() != "2" {
		panic("assertion failed")
	}
	source, err := os.ReadFile("../input.txt")
	if err != nil {
		panic(err)
	}
	fmt.Printf("Go: %s\n", solve(string(source)))
}
