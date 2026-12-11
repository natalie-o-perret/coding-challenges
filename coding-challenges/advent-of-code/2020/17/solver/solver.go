package solver

import (
	"strconv"
	"strings"
)

type point [4]int

func Solve(source string, dimensions, cycles int) string {
	if dimensions != 3 && dimensions != 4 || cycles < 0 {
		panic("Invalid dimensions/cycles")
	}
	rows := strings.Split(strings.ReplaceAll(strings.TrimSpace(source), "\r\n", "\n"), "\n")
	if len(rows[0]) == 0 {
		panic("Empty grid")
	}
	active := map[point]bool{}
	for y, row := range rows {
		if len(row) != len(rows[0]) {
			panic("Ragged grid")
		}
		for x, c := range row {
			if c != '.' && c != '#' {
				panic("Invalid cell")
			}
			if c == '#' {
				active[point{x, y, 0, 0}] = true
			}
		}
	}
	offsets := []point{}
	lo, hi := -1, 1
	if dimensions == 3 {
		lo, hi = 0, 0
	}
	for a := -1; a <= 1; a++ {
		for b := -1; b <= 1; b++ {
			for c := -1; c <= 1; c++ {
				for d := lo; d <= hi; d++ {
					p := point{a, b, c, d}
					if p != (point{}) {
						offsets = append(offsets, p)
					}
				}
			}
		}
	}
	for cycle := 0; cycle < cycles; cycle++ {
		counts := map[point]int{}
		for p := range active {
			for _, delta := range offsets {
				q := point{}
				for i := range q {
					q[i] = p[i] + delta[i]
				}
				counts[q]++
			}
		}
		next := map[point]bool{}
		for p, n := range counts {
			if n == 3 || n == 2 && active[p] {
				next[p] = true
			}
		}
		active = next
	}
	return strconv.Itoa(len(active))
}
func Check() {
	if Solve(".#.\n..#\n###", 3, 6) != "112" || Solve(".#.\n..#\n###", 4, 6) != "848" || Solve("#", 4, 6) != "0" {
		panic("Assertion failed")
	}
}
