package day12

import (
	"strconv"
	"strings"
)

func number(s string) int {
	n, err := strconv.Atoi(s)
	if err != nil || n < 0 {
		panic("invalid node")
	}
	return n
}
func Solve(source string, part int) int64 {
	graph := map[int]map[int]bool{}
	add := func(a, b int) {
		if graph[a] == nil {
			graph[a] = map[int]bool{}
		}
		graph[a][b] = true
	}
	for _, line := range strings.Split(strings.TrimSpace(source), "\n") {
		fields := strings.Split(strings.TrimSpace(line), " <-> ")
		if len(fields) != 2 {
			panic("invalid edge")
		}
		a := number(fields[0])
		for _, text := range strings.Split(fields[1], ", ") {
			b := number(text)
			add(a, b)
			add(b, a)
		}
	}
	if graph[0] == nil {
		panic("missing zero")
	}
	unseen := map[int]bool{}
	for n := range graph {
		unseen[n] = true
	}
	groups, zero := int64(0), int64(0)
	for len(unseen) > 0 {
		root := 0
		for n := range unseen {
			root = n
			break
		}
		pending, seen := []int{root}, map[int]bool{}
		for len(pending) > 0 {
			n := pending[len(pending)-1]
			pending = pending[:len(pending)-1]
			if !seen[n] {
				seen[n] = true
				for b := range graph[n] {
					pending = append(pending, b)
				}
			}
		}
		if seen[0] {
			zero = int64(len(seen))
		}
		for n := range seen {
			delete(unseen, n)
		}
		groups++
	}
	if part == 1 {
		return zero
	}
	return groups
}
