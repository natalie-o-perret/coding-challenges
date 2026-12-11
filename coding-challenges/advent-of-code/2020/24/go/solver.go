package solver

import (
	"strconv"
	"strings"
)

type tile struct{ x, y int }

var directions = map[string]tile{"e": {1, 0}, "w": {-1, 0}, "ne": {1, -1}, "nw": {0, -1}, "se": {0, 1}, "sw": {-1, 1}}

func tiles(source string, days int) int {
	source = strings.TrimRight(strings.ReplaceAll(source, "\r\n", "\n"), "\n")
	if source == "" || days < 0 {
		panic("Expected paths")
	}
	black := map[tile]bool{}
	for _, line := range strings.Split(source, "\n") {
		if line == "" {
			panic("Empty path")
		}
		p := tile{}
		for i := 0; i < len(line); {
			width := 2
			if line[i] == 'e' || line[i] == 'w' {
				width = 1
			}
			if i+width > len(line) {
				panic("Incomplete direction")
			}
			d, ok := directions[line[i:i+width]]
			if !ok {
				panic("Invalid direction")
			}
			p.x += d.x
			p.y += d.y
			i += width
		}
		if black[p] {
			delete(black, p)
		} else {
			black[p] = true
		}
	}
	for day := 0; day < days; day++ {
		counts := map[tile]int{}
		for p := range black {
			for _, d := range directions {
				counts[tile{p.x + d.x, p.y + d.y}]++
			}
		}
		next := map[tile]bool{}
		for p, n := range counts {
			if n == 2 || n == 1 && black[p] {
				next[p] = true
			}
		}
		black = next
	}
	return len(black)
}
func Solve(source string, part int) string {
	days := 0
	if part == 2 {
		days = 100
	}
	return strconv.Itoa(tiles(source, days))
}
func Check() {
	if tiles("esew\nnwwswee", 0) != 2 || tiles("e\ne", 0) != 0 || tiles("e\nw", 1) != 1 || tiles("e", 1) != 0 {
		panic("Self-check failed")
	}
}
