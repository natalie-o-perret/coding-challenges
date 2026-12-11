package main

import (
	"fmt"
	"os"
	"strings"
)

func maxJoltage(bank string, width int) int64 {
	if width < 1 || width > 12 || len(bank) < width {
		panic("not enough batteries")
	}
	for _, c := range bank {
		if c < '1' || c > '9' {
			panic("expected battery ratings 1 through 9")
		}
	}
	start, value := 0, int64(0)
	for remaining := width; remaining > 0; remaining-- {
		best := start
		for index := start + 1; index <= len(bank)-remaining; index++ {
			if bank[index] > bank[best] {
				best = index
			}
		}
		value = value*10 + int64(bank[best]-'0')
		start = best + 1
	}
	return value
}

func totalJoltage(source string, width int) int64 {
	var total int64
	for _, bank := range strings.Split(strings.TrimRight(source, "\r\n"), "\n") {
		value := maxJoltage(strings.TrimRight(bank, "\r"), width)
		if total > (1<<63-1)-value {
			panic("joltage sum overflow")
		}
		total += value
	}
	return total
}

func main() {
	example := "123456789123\n9123456789123\n111111111119"
	if maxJoltage("123456789123", 2) != 93 || maxJoltage("9123456789123", 12) != 923456789123 || maxJoltage("111111111119", 12) != 111111111119 || maxJoltage("999999999999", 12) != 999999999999 || totalJoltage(example, 2) != 211 || totalJoltage(example, 12) != 1158024689365 {
		panic("joltage assertions failed")
	}
	input, err := os.ReadFile("../input.txt")
	if err != nil {
		panic(err)
	}
	fmt.Printf("Go: %d\n", totalJoltage(string(input), 12))
}
