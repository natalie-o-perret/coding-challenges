package solver

import (
	"math/big"
	"regexp"
	"strconv"
	"strings"
)

type rule struct {
	name       string
	a, b, c, d int64
}

func (r rule) accept(n int64) bool { return n >= r.a && n <= r.b || n >= r.c && n <= r.d }
func number(s string) int64 {
	if s == "" {
		panic("Empty number")
	}
	for _, c := range s {
		if c < '0' || c > '9' {
			panic("Invalid number")
		}
	}
	n, e := strconv.ParseInt(s, 10, 64)
	if e != nil {
		panic(e)
	}
	return n
}
func Solve(source string, part int) string {
	sections := strings.Split(strings.ReplaceAll(strings.TrimSpace(source), "\r\n", "\n"), "\n\n")
	if len(sections) != 3 {
		panic("Invalid sections")
	}
	rules := []rule{}
	names := map[string]bool{}
	pattern := regexp.MustCompile(`^([a-z ]+): ([0-9]+)-([0-9]+) or ([0-9]+)-([0-9]+)$`)
	for _, line := range strings.Split(sections[0], "\n") {
		m := pattern.FindStringSubmatch(line)
		if m == nil || names[m[1]] {
			panic("Invalid field")
		}
		r := rule{m[1], number(m[2]), number(m[3]), number(m[4]), number(m[5])}
		if r.a > r.b || r.c > r.d {
			panic("Invalid range")
		}
		rules = append(rules, r)
		names[r.name] = true
	}
	ticket := func(s string) []int64 {
		values := []int64{}
		for _, n := range strings.Split(s, ",") {
			values = append(values, number(n))
		}
		if len(values) != len(rules) {
			panic("Invalid width")
		}
		return values
	}
	own := strings.Split(sections[1], "\n")
	nearby := strings.Split(sections[2], "\n")
	if len(own) != 2 || own[0] != "your ticket:" || nearby[0] != "nearby tickets:" {
		panic("Invalid headers")
	}
	mine := ticket(own[1])
	valid := [][]int64{mine}
	errorRate := big.NewInt(0)
	for _, s := range nearby[1:] {
		t := ticket(s)
		ok := true
		for _, n := range t {
			accepted := false
			for _, r := range rules {
				if r.accept(n) {
					accepted = true
					break
				}
			}
			if !accepted {
				errorRate.Add(errorRate, big.NewInt(n))
				ok = false
			}
		}
		if ok {
			valid = append(valid, t)
		}
	}
	if part == 1 {
		return errorRate.String()
	}
	candidates := make([][]int, len(rules))
	for col := range rules {
		for i, r := range rules {
			ok := true
			for _, t := range valid {
				if !r.accept(t[col]) {
					ok = false
					break
				}
			}
			if ok {
				candidates[col] = append(candidates[col], i)
			}
		}
	}
	mapping := make([]int, len(rules))
	for i := range mapping {
		mapping[i] = -1
	}
	used := make([]bool, len(rules))
	solutions := [][]int{}
	var search func(int)
	search = func(done int) {
		if len(solutions) > 1 {
			return
		}
		if done == len(rules) {
			solutions = append(solutions, append([]int(nil), mapping...))
			return
		}
		col, best := -1, len(rules)+1
		for i := range mapping {
			if mapping[i] >= 0 {
				continue
			}
			n := 0
			for _, r := range candidates[i] {
				if !used[r] {
					n++
				}
			}
			if n < best {
				col, best = i, n
			}
		}
		for _, r := range candidates[col] {
			if !used[r] {
				used[r] = true
				mapping[col] = r
				search(done + 1)
				mapping[col] = -1
				used[r] = false
			}
		}
	}
	search(0)
	if len(solutions) != 1 {
		panic("Impossible or ambiguous assignment")
	}
	answer := big.NewInt(1)
	for col, r := range solutions[0] {
		if strings.HasPrefix(rules[r].name, "departure") {
			answer.Mul(answer, big.NewInt(mine[col]))
		}
	}
	return answer.String()
}
func Check() {
	s := "departure class: 0-1 or 4-19\nrow: 0-5 or 8-19\nseat: 0-13 or 16-19\n\nyour ticket:\n11,12,13\n\nnearby tickets:\n3,9,18\n15,1,5\n5,14,9"
	if Solve(s, 1) != "0" || Solve(s, 2) != "12" || Solve("class: 1-3 or 5-7\nrow: 6-11 or 33-44\nseat: 13-40 or 45-50\n\nyour ticket:\n7,1,14\n\nnearby tickets:\n7,3,47\n40,4,50\n55,2,20\n38,6,12", 1) != "71" {
		panic("Assertion failed")
	}
	func() {
		defer func() {
			if recover() == nil {
				panic("Ambiguous assignment accepted")
			}
		}()
		Solve("a: 0-9 or 20-30\nb: 0-9 or 20-30\n\nyour ticket:\n1,2\n\nnearby tickets:\n3,4", 2)
	}()
}
