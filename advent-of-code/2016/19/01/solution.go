package main

import (
	"fmt"
	"os"
	"strconv"
	"strings"
)

func solve(n uint64) (uint64, uint64) {
	if n == 0 {
		panic("Expected positive elf count")
	}
	p, q := uint64(1), uint64(1)
	for p <= n/2 {
		p *= 2
	}
	for q <= n/3 {
		q *= 3
	}
	b := n
	if n > q && n <= 2*q {
		b = n - q
	} else if n > 2*q {
		b = (n-q)*2 - q
	}
	return (n-p)*2 + 1, b
}
func main() {
	a, b := solve(5)
	if a != 3 || b != 2 {
		panic("sample")
	}
	a, b = solve(1)
	if a != 1 || b != 1 {
		panic("singleton")
	}
	input, err := os.ReadFile("../input.txt")
	if err != nil {
		panic(err)
	}
	n, err := strconv.ParseUint(strings.TrimSpace(string(input)), 10, 63)
	if err != nil {
		panic(err)
	}
	a, _ = solve(n)
	fmt.Printf("Go: %d\n", a)
}
