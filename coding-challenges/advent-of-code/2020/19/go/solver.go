package solver

import (
	"strconv"
	"strings"
)

type rule struct {
	terminal byte
	branches [][]int
}
type cell struct{ rule, start int }

func number(s string) int {
	if s == "" {
		panic("Missing number")
	}
	for _, c := range s {
		if c < '0' || c > '9' {
			panic("Invalid rule number")
		}
	}
	n, err := strconv.Atoi(s)
	if err != nil {
		panic(err)
	}
	return n
}
func Solve(source string, part int) string {
	sections := strings.Split(strings.TrimSpace(strings.ReplaceAll(source, "\r\n", "\n")), "\n\n")
	if len(sections) != 2 {
		panic("Expected rules and messages")
	}
	rules := map[int]rule{}
	for _, line := range strings.Split(sections[0], "\n") {
		key, body, ok := strings.Cut(line, ": ")
		if !ok {
			panic("Invalid rule")
		}
		id := number(key)
		if _, exists := rules[id]; exists {
			panic("Duplicate rule")
		}
		r := rule{}
		if body == "\"a\"" || body == "\"b\"" {
			r.terminal = body[1]
		} else {
			for _, branch := range strings.Split(body, " | ") {
				values := []int{}
				for _, word := range strings.Fields(branch) {
					values = append(values, number(word))
				}
				if len(values) == 0 {
					panic("Empty rule")
				}
				r.branches = append(r.branches, values)
			}
		}
		rules[id] = r
	}
	if _, ok := rules[0]; !ok {
		panic("Missing rule zero")
	}
	for _, r := range rules {
		for _, branch := range r.branches {
			for _, id := range branch {
				if _, ok := rules[id]; !ok {
					panic("Undefined rule")
				}
			}
		}
	}
	if part == 2 {
		if _, ok := rules[8]; ok {
			if _, ok := rules[42]; !ok {
				panic("Missing rule 42")
			}
			rules[8] = rule{branches: [][]int{{42}, {42, 8}}}
		}
		if _, ok := rules[11]; ok {
			if _, ok := rules[42]; !ok {
				panic("Missing rule 42")
			}
			if _, ok := rules[31]; !ok {
				panic("Missing rule 31")
			}
			rules[11] = rule{branches: [][]int{{42, 31}, {42, 11, 31}}}
		}
	}
	answer := 0
	for _, message := range strings.Split(sections[1], "\n") {
		if message == "" {
			panic("Empty message")
		}
		for _, c := range message {
			if c != 'a' && c != 'b' {
				panic("Invalid message")
			}
		}
		n := len(message)
		chart := map[cell]map[int]bool{}
		for id := range rules {
			for start := 0; start <= n; start++ {
				chart[cell{id, start}] = map[int]bool{}
			}
		}
		changed := true
		for changed {
			changed = false
			for id, r := range rules {
				for start := 0; start < n; start++ {
					ends := map[int]bool{}
					if r.terminal != 0 {
						if message[start] == r.terminal {
							ends[start+1] = true
						}
					} else {
						for _, branch := range r.branches {
							positions := map[int]bool{start: true}
							for _, child := range branch {
								next := map[int]bool{}
								for p := range positions {
									for end := range chart[cell{child, p}] {
										next[end] = true
									}
								}
								positions = next
							}
							for end := range positions {
								ends[end] = true
							}
						}
					}
					for end := range ends {
						if !chart[cell{id, start}][end] {
							chart[cell{id, start}][end] = true
							changed = true
						}
					}
				}
			}
		}
		if chart[cell{0, 0}][n] {
			answer++
		}
	}
	return strconv.Itoa(answer)
}
func Check() {
	if Solve("0: 1\n1: 1 2 | 2\n2: \"a\"\n\na\naa\naaa\nb", 1) != "3" {
		panic("Left recursion failed")
	}
	text := "0: 8 11\n8: 42\n11: 42 31\n42: \"a\"\n31: \"b\"\n\naab\naaab\naaaabb\nab"
	if Solve(text, 1) != "1" || Solve(text, 2) != "3" {
		panic("Recursive rules failed")
	}
}
