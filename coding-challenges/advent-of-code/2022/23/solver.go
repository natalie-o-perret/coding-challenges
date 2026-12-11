package day23

import (
	"strconv"
	"strings"
)

func Solve(s string, p int) string {
	elves := map[[2]int]bool{}
	for y, row := range strings.Fields(s) {
		for x, c := range row {
			if c == '#' {
				elves[[2]int{x, y}] = true
			} else if c != '.' {
				panic("tile")
			}
		}
	}
	if len(elves) == 0 {
		panic("empty elves")
	}
	dirs := [][2]int{{0, -1}, {0, 1}, {-1, 0}, {1, 0}}
	for round := 0; ; round++ {
		proposals := map[[2]int][2]int{}
		counts := map[[2]int]int{}
		for v := range elves {
			neighbour := false
			for dx := -1; dx <= 1; dx++ {
				for dy := -1; dy <= 1; dy++ {
					if (dx != 0 || dy != 0) && elves[[2]int{v[0] + dx, v[1] + dy}] {
						neighbour = true
					}
				}
			}
			if !neighbour {
				continue
			}
			for i := 0; i < 4; i++ {
				d := dirs[(round+i)%4]
				clear := true
				for z := -1; z <= 1; z++ {
					n := [2]int{v[0] + z, v[1] + d[1]}
					if d[0] != 0 {
						n = [2]int{v[0] + d[0], v[1] + z}
					}
					if elves[n] {
						clear = false
					}
				}
				if clear {
					n := [2]int{v[0] + d[0], v[1] + d[1]}
					proposals[v] = n
					counts[n]++
					break
				}
			}
		}
		moved := false
		for old, n := range proposals {
			if counts[n] == 1 {
				delete(elves, old)
				elves[n] = true
				moved = true
			}
		}
		if p == 2 && !moved {
			return strconv.Itoa(round + 1)
		}
		if p == 1 && round == 9 {
			first := true
			lo, hi := [2]int{}, [2]int{}
			for v := range elves {
				if first {
					lo, hi = v, v
					first = false
				}
				for i := 0; i < 2; i++ {
					lo[i] = min(lo[i], v[i])
					hi[i] = max(hi[i], v[i])
				}
			}
			return strconv.Itoa((hi[0]-lo[0]+1)*(hi[1]-lo[1]+1) - len(elves))
		}
	}
}
