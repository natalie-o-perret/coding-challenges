package main

import (
	"fmt"
	"os"
	"strconv"
	"strings"
)

func parse(text string) uint64 {
	text = strings.TrimSpace(text)
	if text == "" {
		panic("Expected one positive integer")
	}
	for _, c := range text {
		if c < '0' || c > '9' {
			panic("Expected one positive integer")
		}
	}
	value, err := strconv.ParseUint(text, 10, 64)
	if err != nil || value == 0 {
		panic("Expected one positive integer")
	}
	return value
}

func sieve(limit int, factor uint64, cap int) []uint64 {
	houses := make([]uint64, limit+1)
	for elf := 1; elf <= limit; elf++ {
		last := limit
		if cap > 0 && elf <= limit/cap {
			last = elf * cap
		}
		gift := uint64(elf) * factor
		for house := elf; house <= last; house += elf {
			if ^uint64(0)-houses[house] < gift {
				houses[house] = ^uint64(0)
			} else {
				houses[house] += gift
			}
		}
	}
	return houses
}

func solve(target, factor uint64, cap int) int {
	if target == 0 {
		panic("Target must be positive")
	}
	// The house's own elf guarantees a result within this bound.
	bound := (target-1)/factor + 1
	if bound >= uint64(^uint(0)>>1) {
		panic("Sieve exceeds array capacity")
	}
	for house, presents := range sieve(int(bound), factor, cap) {
		if house > 0 && presents >= target {
			return house
		}
	}
	panic("Unreachable sieve bound")
}

func check(ok bool) {
	if !ok {
		panic("Self-check failed")
	}
}

func main() {
	check(solve(150, 10, 0) == 8 && solve(150, 11, 50) == 8)
	for _, config := range [][2]int{{10, 0}, {11, 50}} {
		factor, cap := uint64(config[0]), config[1]
		houses := sieve(100, factor, cap)
		for house := 1; house <= 100; house++ {
			var expected uint64
			for elf := 1; elf <= house; elf++ {
				if house%elf == 0 && (cap == 0 || house/elf <= cap) {
					expected += uint64(elf) * factor
				}
			}
			check(houses[house] == expected)
		}
		for _, target := range []uint64{1, factor, factor + 1, 149, 150, 151, 910, 1001} {
			expected := 1
			for houses[expected] < target {
				expected++
			}
			check(solve(target, factor, cap) == expected)
		}
	}
	check(sieve(51, 11, 50)[51] == 781 && sieve(50, 11, 50)[50] == 1023)
	check(sieve(36, 10, 0)[36] == 910)
	input, err := os.ReadFile("../input.txt")
	if err != nil {
		panic(err)
	}
	fmt.Printf("Go: %d\n", solve(parse(string(input)), 11, 50))
}
