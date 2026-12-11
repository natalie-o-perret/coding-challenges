package day19

import (
	"strings"
)

func Trace(source string) (string, int) {
	grid := strings.Split(strings.TrimRight(strings.ReplaceAll(source, "\r", ""), "\n"), "\n")
	if len(grid) == 0 || strings.Count(grid[0], "|") != 1 {
		panic("Expected one entrance")
	}
	at := func(x, y int) byte {
		if y < 0 || y >= len(grid) || x < 0 || x >= len(grid[y]) {
			return ' '
		}
		return grid[y][x]
	}
	x, y, dx, dy, steps := strings.IndexByte(grid[0], '|'), 0, 0, 1, 0
	letters := []byte{}
	seen := map[[4]int]bool{}
	for at(x, y) != ' ' {
		state := [4]int{x, y, dx, dy}
		if seen[state] {
			panic("Cyclic path")
		}
		seen[state] = true
		cell := at(x, y)
		if cell >= 'A' && cell <= 'Z' || cell >= 'a' && cell <= 'z' {
			letters = append(letters, cell)
		} else if cell == '+' {
			turns := [][2]int{}
			for _, p := range [][2]int{{dy, dx}, {-dy, -dx}} {
				if at(x+p[0], y+p[1]) != ' ' {
					turns = append(turns, p)
				}
			}
			if len(turns) != 1 {
				panic("Ambiguous junction")
			}
			dx, dy = turns[0][0], turns[0][1]
		} else if cell != '|' && cell != '-' {
			panic("Invalid path cell")
		}
		x += dx
		y += dy
		steps++
	}
	return string(letters), steps
}
