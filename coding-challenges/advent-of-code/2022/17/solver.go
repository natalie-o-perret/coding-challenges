package day17

import (
	"strconv"
	"strings"
)

var shapes = [][][2]int{{{0, 0}, {1, 0}, {2, 0}, {3, 0}}, {{1, 0}, {0, 1}, {1, 1}, {2, 1}, {1, 2}}, {{0, 0}, {1, 0}, {2, 0}, {2, 1}, {2, 2}}, {{0, 0}, {0, 1}, {0, 2}, {0, 3}}, {{0, 0}, {1, 0}, {0, 1}, {1, 1}}}

func Tower(s string, count int64) int64 {
	jets := strings.TrimSpace(s)
	if jets == "" || strings.Trim(jets, "<>") != "" {
		panic("jets")
	}
	occupied := map[[2]int]bool{}
	top, jet := 0, 0
	rock, extra := int64(0), int64(0)
	window, skipped := 64, false
	queries := []int{}
	type key struct {
		shape, jet int
		profile    string
	}
	type candidate struct {
		rock               int64
		height, firstQuery int
	}
	seen := map[key]candidate{}
	for rock < count {
		shape := shapes[rock%5]
		x, y := 2, top+4
		fits := func(a, b int) bool {
			for _, d := range shape {
				if a+d[0] < 0 || a+d[0] >= 7 || b+d[1] <= 0 || occupied[[2]int{a + d[0], b + d[1]}] {
					return false
				}
			}
			return true
		}
		lowestQuery := y
		for {
			// Every shape starts at local y=0, so this bounds both collision probes.
			lowestQuery = min(lowestQuery, y-1)
			dx := 1
			if jets[jet] == '<' {
				dx = -1
			}
			jet = (jet + 1) % len(jets)
			if fits(x+dx, y) {
				x += dx
			}
			if fits(x, y-1) {
				y--
			} else {
				for _, d := range shape {
					occupied[[2]int{x + d[0], y + d[1]}] = true
					top = max(top, y+d[1])
				}
				break
			}
		}
		rock++
		if skipped {
			continue
		}
		queries = append(queries, lowestQuery)
		if top < window {
			continue
		}
		profile := make([]byte, window)
		for row := top - window + 1; row <= top; row++ {
			for x := 0; x < 7; x++ {
				if occupied[[2]int{x, row}] {
					profile[row-(top-window+1)] |= 1 << x
				}
			}
		}
		k := key{int(rock % 5), jet, string(profile)}
		if old, ok := seen[k]; ok {
			low := queries[old.firstQuery]
			for _, y := range queries[old.firstQuery:] {
				low = min(low, y)
			}
			// No query below the matching window makes each future period a translation.
			if low > old.height-window {
				repeats := (count - rock) / (rock - old.rock)
				rock += repeats * (rock - old.rock)
				extra += repeats * int64(top-old.height)
				skipped = true
			} else {
				window *= 2
				clear(seen)
				queries = nil
			}
		} else {
			seen[k] = candidate{rock, top, len(queries)}
		}
	}
	return int64(top) + extra
}
func Solve(s string, p int) string {
	n := int64(2022)
	if p == 2 {
		n = 1000000000000
	}
	return strconv.FormatInt(Tower(s, n), 10)
}
