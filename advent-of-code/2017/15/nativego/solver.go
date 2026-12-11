package day15

import (
	"fmt"
	"strconv"
	"strings"
)

func Judge(a, b uint64, pairs int, ma, mb uint64) int64 {
	matches := int64(0)
	for i := 0; i < pairs; i++ {
		for {
			a = a * 16807 % 2147483647
			if a%ma == 0 {
				break
			}
		}
		for {
			b = b * 48271 % 2147483647
			if b%mb == 0 {
				break
			}
		}
		if a&65535 == b&65535 {
			matches++
		}
	}
	return matches
}
func Solve(source string, part int) int64 {
	lines := strings.Split(strings.TrimSpace(source), "\n")
	if len(lines) != 2 {
		panic("expected two seeds")
	}
	seeds := [2]uint64{}
	for i, line := range lines {
		prefix := fmt.Sprintf("Generator %c starts with ", 'A'+i)
		if !strings.HasPrefix(line, prefix) {
			panic("invalid generator")
		}
		n, err := strconv.ParseUint(strings.TrimSpace(strings.TrimPrefix(line, prefix)), 10, 64)
		if err != nil || n == 0 || n >= 2147483647 {
			panic("invalid seed")
		}
		seeds[i] = n
	}
	if part == 1 {
		return Judge(seeds[0], seeds[1], 40000000, 1, 1)
	}
	return Judge(seeds[0], seeds[1], 5000000, 4, 8)
}
