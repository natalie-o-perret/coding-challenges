package day08

import (
	"strconv"
	"strings"
)

func Solve(s string, p int) string {
	g := strings.Fields(s)
	h, w := len(g), len(g[0])
	for _, r := range g {
		if len(r) != w {
			panic("grid")
		}
	}
	visible, best := 0, 0
	for y := 0; y < h; y++ {
		for x := 0; x < w; x++ {
			score, seen := 1, false
			for _, d := range [][2]int{{1, 0}, {-1, 0}, {0, 1}, {0, -1}} {
				a, b, distance := x+d[0], y+d[1], 0
				for a >= 0 && a < w && b >= 0 && b < h {
					distance++
					if g[b][a] >= g[y][x] {
						break
					}
					a += d[0]
					b += d[1]
				}
				if a < 0 || a >= w || b < 0 || b >= h {
					seen = true
				}
				score *= distance
			}
			if seen {
				visible++
			}
			best = max(best, score)
		}
	}
	if p == 1 {
		return strconv.Itoa(visible)
	}
	return strconv.Itoa(best)
}
