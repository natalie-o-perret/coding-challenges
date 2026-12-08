package main

import (
	"fmt"
	"os"
	"strconv"
	"strings"
)

func solve(source string, target int) (int64, int64) {
	if target < 0 {
		panic("negative target")
	}
	var capacities []int
	for _, line := range strings.Split(source, "\n") {
		line = strings.TrimSpace(line)
		if line == "" {
			continue
		}
		value, err := strconv.Atoi(line)
		if err != nil || value < 0 {
			panic("invalid capacity")
		}
		capacities = append(capacities, value)
	}
	counts := make([]int64, len(capacities)+1)
	var visit func(int, int, int)
	visit = func(index, remaining, used int) {
		if index == len(capacities) {
			if remaining == 0 {
				counts[used]++
			}
			return
		}
		visit(index+1, remaining, used)
		if capacities[index] <= remaining {
			visit(index+1, remaining-capacities[index], used+1)
		}
	}
	visit(0, target, 0)
	var total, minimum int64
	for _, count := range counts {
		total += count
		if minimum == 0 && count > 0 {
			minimum = count
		}
	}
	return total, minimum
}

func main() {
	for _, test := range []struct {
		input          string
		target         int
		total, minimum int64
	}{
		{"20\n15\n10\n5\n5", 25, 4, 3}, {"100\n50\n50\n75\n75\n150", 150, 4, 1},
		{"5\n5", 5, 2, 2}, {"5", 6, 0, 0}, {"", 0, 1, 1}, {"0", 0, 2, 1},
	} {
		total, minimum := solve(test.input, test.target)
		if total != test.total || minimum != test.minimum {
			panic("self-check failed")
		}
	}
	input, err := os.ReadFile("../input.txt")
	if err != nil {
		panic(err)
	}
	_, answer := solve(string(input), 150)
	fmt.Printf("Go: %d\n", answer)
}
