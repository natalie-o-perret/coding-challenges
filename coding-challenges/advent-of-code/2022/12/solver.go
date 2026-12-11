package day12

import (
	"strconv"
	"strings"
)

func Solve(s string, p int) string {
	g := strings.Fields(s)
	h, w := len(g), len(g[0])
	heights := map[[2]int]int{}
	var start, end [2]int
	found := 0
	for y, row := range g {
		if len(row) != w {
			panic("grid")
		}
		for x, c := range row {
			if c == 'S' {
				start = [2]int{x, y}
				c = 'a'
				found |= 1
			}
			if c == 'E' {
				end = [2]int{x, y}
				c = 'z'
				found |= 2
			}
			if c < 'a' || c > 'z' {
				panic("height")
			}
			heights[[2]int{x, y}] = int(c - 'a')
		}
	}
	if found != 3 {
		panic("endpoints")
	}
	_ = h
	q := [][3]int{{end[0], end[1], 0}}
	seen := map[[2]int]bool{end: true}
	for len(q) > 0 {
		v := q[0]
		q = q[1:]
		pos := [2]int{v[0], v[1]}
		if p == 1 && pos == start || p == 2 && heights[pos] == 0 {
			return strconv.Itoa(v[2])
		}
		for _, d := range [][2]int{{1, 0}, {-1, 0}, {0, 1}, {0, -1}} {
			n := [2]int{v[0] + d[0], v[1] + d[1]}
			height, ok := heights[n]
			if ok && !seen[n] && height >= heights[pos]-1 {
				seen[n] = true
				q = append(q, [3]int{n[0], n[1], v[2] + 1})
			}
		}
	}
	panic("unreachable end")
}
