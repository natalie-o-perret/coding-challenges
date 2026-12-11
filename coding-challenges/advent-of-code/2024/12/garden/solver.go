package garden

import "strings"

type point struct{ x, y int }

func Solve(source string, sides bool) int64 {
	rows := strings.Split(strings.TrimSpace(strings.ReplaceAll(source, "\r\n", "\n")), "\n")
	w := len(rows[0])
	if w == 0 {
		panic("Empty garden")
	}
	grid := map[point]rune{}
	unseen := map[point]bool{}
	for y, r := range rows {
		if len(r) != w {
			panic("Ragged garden")
		}
		for x, c := range r {
			p := point{x, y}
			grid[p] = c
			unseen[p] = true
		}
	}
	var total int64
	for len(unseen) > 0 {
		var seed point
		for p := range unseen {
			seed = p
			break
		}
		delete(unseen, seed)
		region := map[point]bool{seed: true}
		todo := []point{seed}
		for len(todo) > 0 {
			p := todo[len(todo)-1]
			todo = todo[:len(todo)-1]
			for _, d := range []point{{1, 0}, {-1, 0}, {0, 1}, {0, -1}} {
				q := point{p.x + d.x, p.y + d.y}
				if unseen[q] && grid[q] == grid[seed] {
					delete(unseen, q)
					region[q] = true
					todo = append(todo, q)
				}
			}
		}
		var edges, corners int64
		for p := range region {
			for _, d := range []point{{1, 0}, {-1, 0}, {0, 1}, {0, -1}} {
				if !region[point{p.x + d.x, p.y + d.y}] {
					edges++
				}
			}
			for _, dx := range []int{-1, 1} {
				for _, dy := range []int{-1, 1} {
					a, b := region[point{p.x + dx, p.y}], region[point{p.x, p.y + dy}]
					if !a && !b || a && b && !region[point{p.x + dx, p.y + dy}] {
						corners++
					}
				}
			}
		}
		boundary := edges
		if sides {
			boundary = corners
		}
		total += int64(len(region)) * boundary
	}
	return total
}
