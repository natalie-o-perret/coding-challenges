package solver

import (
	"strconv"
	"strings"
)

type point struct{ y, x int }

func Solve(source string, part int) string {
	rows := strings.Split(strings.ReplaceAll(strings.TrimSpace(source), "\r\n", "\n"), "\n")
	h, w := len(rows), len(rows[0])
	if w == 0 {
		panic("Empty grid")
	}
	seats := map[point]bool{}
	occupied := map[point]bool{}
	for y, row := range rows {
		if len(row) != w {
			panic("Ragged grid")
		}
		for x, c := range row {
			if c != '.' && c != 'L' && c != '#' {
				panic("Invalid seat")
			}
			if c != '.' {
				seats[point{y, x}] = true
			}
			if c == '#' {
				occupied[point{y, x}] = true
			}
		}
	}
	neighbours := map[point][]point{}
	for p := range seats {
		for dy := -1; dy <= 1; dy++ {
			for dx := -1; dx <= 1; dx++ {
				if dy == 0 && dx == 0 {
					continue
				}
				for y, x := p.y+dy, p.x+dx; y >= 0 && y < h && x >= 0 && x < w; y, x = y+dy, x+dx {
					n := point{y, x}
					if seats[n] {
						neighbours[p] = append(neighbours[p], n)
						break
					}
					if part == 1 {
						break
					}
				}
			}
		}
	}
	threshold := 4
	if part == 2 {
		threshold = 5
	}
	for {
		next := map[point]bool{}
		changed := false
		for p := range seats {
			n := 0
			for _, q := range neighbours[p] {
				if occupied[q] {
					n++
				}
			}
			if occupied[p] && n < threshold || !occupied[p] && n == 0 {
				next[p] = true
			}
			if next[p] != occupied[p] {
				changed = true
			}
		}
		if !changed {
			return strconv.Itoa(len(next))
		}
		occupied = next
	}
}
func Check() {
	s := "L.LL.LL.LL\nLLLLLLL.LL\nL.L.L..L..\nLLLL.LL.LL\nL.LL.LL.LL\nL.LLLLL.LL\n..L.L.....\nLLLLLLLLLL\nL.LLLLLL.L\nL.LLLLL.LL"
	if Solve(s, 1) != "37" || Solve(s, 2) != "26" || Solve("...", 2) != "0" {
		panic("Assertion failed")
	}
}
