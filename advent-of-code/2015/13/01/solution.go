package main

import (
	"fmt"
	"math"
	"os"
	"regexp"
	"sort"
	"strconv"
	"strings"
)

func maximum(weights [][]int64) int64 {
	order := make([]int, len(weights))
	for i := range order {
		order[i] = i
	}
	var search func(int) int64
	search = func(depth int) int64 {
		if depth == len(order) {
			var score int64
			for i, a := range order {
				b := order[(i+1)%len(order)]
				score += weights[a][b] + weights[b][a]
			}
			return score
		}
		best := int64(math.MinInt64)
		for i := depth; i < len(order); i++ {
			order[depth], order[i] = order[i], order[depth]
			best = max(best, search(depth+1))
			order[depth], order[i] = order[i], order[depth]
		}
		return best
	}
	return search(1)
}

func solve(source string, includeSelf bool) int64 {
	pattern := regexp.MustCompile(`^([A-Za-z]+) would (gain|lose) ([0-9]+) happiness units by sitting next to ([A-Za-z]+)\.$`)
	edges := map[[2]string]int64{}
	guests := map[string]bool{}
	for _, line := range strings.Split(source, "\n") {
		line = strings.TrimSpace(line)
		if line == "" {
			continue
		}
		m := pattern.FindStringSubmatch(line)
		if m == nil {
			panic("Invalid happiness statement: " + line)
		}
		a, b := m[1], m[4]
		key := [2]string{a, b}
		if _, exists := edges[key]; a == b || exists {
			panic("Self or duplicate happiness statement")
		}
		amount, err := strconv.ParseInt(m[3], 10, 64)
		if err != nil {
			panic(err)
		}
		if m[2] == "lose" {
			amount = -amount
		}
		edges[key] = amount
		guests[a], guests[b] = true, true
	}
	names := make([]string, 0, len(guests))
	for name := range guests {
		names = append(names, name)
	}
	sort.Strings(names)
	if len(names) < 2 {
		panic("Expected at least two guests")
	}
	count := len(names)
	if includeSelf {
		count++
	}
	weights := make([][]int64, count)
	for i := range weights {
		weights[i] = make([]int64, count)
	}
	for a, from := range names {
		for b, to := range names {
			if a != b {
				value, ok := edges[[2]string{from, to}]
				if !ok {
					panic("Missing happiness statement")
				}
				weights[a][b] = value
			}
		}
	}
	return maximum(weights)
}

const sample = `Alice would gain 54 happiness units by sitting next to Bob.
Alice would lose 79 happiness units by sitting next to Carol.
Alice would lose 2 happiness units by sitting next to David.
Bob would gain 83 happiness units by sitting next to Alice.
Bob would lose 7 happiness units by sitting next to Carol.
Bob would lose 63 happiness units by sitting next to David.
Carol would lose 62 happiness units by sitting next to Alice.
Carol would gain 60 happiness units by sitting next to Bob.
Carol would gain 55 happiness units by sitting next to David.
David would gain 46 happiness units by sitting next to Alice.
David would lose 7 happiness units by sitting next to Bob.
David would gain 41 happiness units by sitting next to Carol.`

func main() {
	if solve(sample, false) != 330 || solve(sample, true) != 286 ||
		maximum([][]int64{{0, -1, -1}, {-1, 0, -1}, {-1, -1, 0}}) != -6 {
		panic("Happiness self-check failed")
	}
	input, err := os.ReadFile("../input.txt")
	if err != nil {
		panic(err)
	}
	fmt.Printf("Go: %d\n", solve(string(input), false))
}
