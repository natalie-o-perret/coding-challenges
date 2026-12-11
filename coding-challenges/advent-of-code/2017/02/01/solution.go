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
	answer := int64(0)
	for _, line := range strings.Split(strings.TrimSpace(source), "\n") {
		fields := strings.Fields(line)
		if len(fields) == 0 {
			panic("empty row")
		}
		row := make([]int64, len(fields))
		for i, s := range fields {
			row[i] = number(s)
			if row[i] <= 0 {
				panic("nonpositive cell")
			}
		}
		low, high := row[0], row[0]
		count, quotient := 0, int64(0)
		for i, a := range row {
			if a < low {
				low = a
			}
			if a > high {
				high = a
			}
			for _, b := range row[i+1:] {
				x, y := a, b
				if x < y {
					x, y = y, x
				}
				if x%y == 0 {
					count++
					quotient = x / y
				}
			}
		}
		if part == 1 {
			answer = checkedAdd(answer, high-low)
		} else {
			if count != 1 {
				panic("ambiguous pair")
			}
			answer = checkedAdd(answer, quotient)
		}
	}
	return strconv.FormatInt(answer, 10)
}
func main() {
	if solve("2 4\n3 9", 1) != "8" {
		panic("edge case failed")
	}
	if solve("5 9 2 8\n9 4 7 3\n3 8 6 5", 1) != "18" {
		panic("sample failed")
	}
	data, err := os.ReadFile("../input.txt")
	if err != nil {
		panic(err)
	}
	fmt.Println("Go:", solve(string(data), 1))
}
