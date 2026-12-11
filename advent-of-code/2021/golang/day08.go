package aoc2021

import (
	"math/bits"
	"strings"
)

func segments(word string) int {
	mask := 0
	for _, letter := range word {
		require(letter >= 'a' && letter <= 'g', "invalid segment")
		bit := 1 << (letter - 'a')
		require(mask&bit == 0, "duplicate segment")
		mask |= bit
	}
	return mask
}

func Day08(source string, part int) string {
	total := 0
	for _, line := range lines(source) {
		halves := strings.Split(line, "|")
		require(len(halves) == 2, "invalid display")
		input, output := strings.Fields(halves[0]), strings.Fields(halves[1])
		require(len(input) == 10 && len(output) == 4, "invalid display lengths")
		patterns, digits, lookup := []int{}, [10]int{}, map[int]int{}
		seen := map[int]bool{}
		for _, word := range input {
			mask := segments(word)
			require(!seen[mask], "duplicate pattern")
			seen[mask] = true
			patterns = append(patterns, mask)
			switch bits.OnesCount(uint(mask)) {
			case 2:
				digits[1] = mask
			case 3:
				digits[7] = mask
			case 4:
				digits[4] = mask
			case 7:
				digits[8] = mask
			}
		}
		for _, word := range output {
			segments(word)
		}
		if part == 1 {
			for _, word := range output {
				if len(word) == 2 || len(word) == 3 || len(word) == 4 || len(word) == 7 {
					total++
				}
			}
			continue
		}
		require(digits[1] != 0 && digits[4] != 0 && digits[7] != 0 && digits[8] != 0, "missing unique digit")
		for _, mask := range patterns {
			if bits.OnesCount(uint(mask)) == 6 {
				if mask&digits[4] == digits[4] {
					digits[9] = mask
				} else if mask&digits[1] == digits[1] {
					digits[0] = mask
				} else {
					digits[6] = mask
				}
			}
		}
		require(digits[0] != 0 && digits[6] != 0 && digits[9] != 0, "missing six-segment digit")
		for _, mask := range patterns {
			if bits.OnesCount(uint(mask)) == 5 {
				if mask&digits[1] == digits[1] {
					digits[3] = mask
				} else if mask&digits[6] == mask {
					digits[5] = mask
				} else {
					digits[2] = mask
				}
			}
		}
		for digit, mask := range digits {
			require(mask != 0, "missing digit")
			lookup[mask] = digit
		}
		require(len(lookup) == 10, "ambiguous digits")
		value := 0
		for _, word := range output {
			digit, ok := lookup[segments(word)]
			require(ok, "unknown output")
			value = value*10 + digit
		}
		total = plus(total, value)
	}
	return answer(total)
}
