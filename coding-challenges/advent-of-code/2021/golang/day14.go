package aoc2021

import (
	"math/big"
	"strings"
)

func addCount(counts map[string]*big.Int, key string, count *big.Int) {
	if counts[key] == nil {
		counts[key] = new(big.Int)
	}
	counts[key].Add(counts[key], count)
}

func Polymer(source string, steps int) string {
	input := lines(source)
	require(len(input) > 0, "missing polymer")
	template := input[0]
	rules := map[string]string{}
	for _, c := range template {
		require(c >= 'A' && c <= 'Z', "invalid polymer template")
	}
	for _, line := range input[1:] {
		pair := strings.Split(line, " -> ")
		require(len(pair) == 2 && len(pair[0]) == 2 && len(pair[1]) == 1, "invalid polymer rule")
		for _, c := range pair[0] + pair[1] {
			require(c >= 'A' && c <= 'Z', "invalid polymer rule")
		}
		_, exists := rules[pair[0]]
		require(!exists, "duplicate polymer rule")
		rules[pair[0]] = pair[1]
	}
	pairs := map[string]*big.Int{}
	for i := 0; i+1 < len(template); i++ {
		addCount(pairs, template[i:i+2], big.NewInt(1))
	}
	for step := 0; step < steps; step++ {
		next := map[string]*big.Int{}
		for pair, count := range pairs {
			if insertion, ok := rules[pair]; ok {
				addCount(next, pair[:1]+insertion, count)
				addCount(next, insertion+pair[1:], count)
			} else {
				addCount(next, pair, count)
			}
		}
		pairs = next
	}
	counts := map[string]*big.Int{template[len(template)-1:]: big.NewInt(1)}
	for pair, count := range pairs {
		addCount(counts, pair[:1], count)
	}
	var low, high *big.Int
	for _, count := range counts {
		if low == nil || count.Cmp(low) < 0 {
			low = count
		}
		if high == nil || count.Cmp(high) > 0 {
			high = count
		}
	}
	return new(big.Int).Sub(high, low).String()
}

func Day14(source string, part int) string {
	steps := 10
	if part == 2 {
		steps = 40
	}
	return Polymer(source, steps)
}
