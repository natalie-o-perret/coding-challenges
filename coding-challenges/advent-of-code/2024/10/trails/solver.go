package trails

import "strings"

type point struct{ x, y int }

func Solve(source string, ratings bool) int64 {
	rows := strings.Split(strings.TrimSpace(strings.ReplaceAll(source, "\r\n", "\n")), "\n")
	w := len(rows[0])
	if w == 0 {
		panic("Empty map")
	}
	grid := map[point]byte{}
	for y, r := range rows {
		if len(r) != w {
			panic("Ragged map")
		}
		for x, c := range []byte(r) {
			if c < '0' || c > '9' {
				panic("Invalid height")
			}
			grid[point{x, y}] = c
		}
	}
	ends := map[point]map[point]bool{}
	paths := map[point]int64{}
	for h := byte('9'); h >= '0'; h-- {
		for p, c := range grid {
			if c != h {
				continue
			}
			e := map[point]bool{}
			var n int64
			if h == '9' {
				e[p] = true
				n = 1
			} else {
				for _, d := range []point{{1, 0}, {-1, 0}, {0, 1}, {0, -1}} {
					q := point{p.x + d.x, p.y + d.y}
					if grid[q] == h+1 {
						for end := range ends[q] {
							e[end] = true
						}
						n += paths[q]
					}
				}
			}
			ends[p] = e
			paths[p] = n
		}
	}
	var total int64
	for p, c := range grid {
		if c == '0' {
			if ratings {
				total += paths[p]
			} else {
				total += int64(len(ends[p]))
			}
		}
	}
	return total
}
