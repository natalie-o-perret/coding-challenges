package day06

import (
	"math/bits"
	"strings"
)

func Solve(text string, part int) int64 {
	var total int64
	var group uint32
	if part == 2 {
		group = (1 << 26) - 1
	}
	people := 0
	for _, line := range append(strings.Split(strings.ReplaceAll(text, "\r\n", "\n"), "\n"), "") {
		if line == "" {
			if people > 0 {
				total += int64(bits.OnesCount32(group))
			}
			people = 0
			group = 0
			if part == 2 {
				group = (1 << 26) - 1
			}
		} else {
			var mask uint32
			for _, c := range line {
				if c < 'a' || c > 'z' {
					panic("invalid answer")
				}
				mask |= 1 << uint(c-'a')
			}
			if part == 1 {
				group |= mask
			} else {
				group &= mask
			}
			people++
		}
	}
	return total
}
