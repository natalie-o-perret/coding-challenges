package day05

import "strings"

func Solve(text string, part int) int64 {
	seats := map[int]bool{}
	lo, hi := 1024, -1
	for _, line := range strings.Split(strings.TrimSuffix(strings.ReplaceAll(text, "\r\n", "\n"), "\n"), "\n") {
		if len(line) != 10 {
			panic("invalid boarding pass")
		}
		id := 0
		for i, c := range line {
			if (i < 7 && c != 'F' && c != 'B') || (i >= 7 && c != 'L' && c != 'R') {
				panic("invalid boarding character")
			}
			id *= 2
			if c == 'B' || c == 'R' {
				id++
			}
		}
		if seats[id] {
			panic("duplicate seat")
		}
		seats[id] = true
		if id < lo {
			lo = id
		}
		if id > hi {
			hi = id
		}
	}
	if part == 1 {
		return int64(hi)
	}
	found := -1
	for s := lo + 1; s < hi; s++ {
		if !seats[s] && seats[s-1] && seats[s+1] {
			if found != -1 {
				panic("ambiguous missing seat")
			}
			found = s
		}
	}
	if found < 0 {
		panic("no missing seat")
	}
	return int64(found)
}
