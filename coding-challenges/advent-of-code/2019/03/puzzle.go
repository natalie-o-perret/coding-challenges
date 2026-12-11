package puzzle

import (
	"strconv"
	"strings"
)

type point struct{ x, y int64 }

func abs(n int64) int64 {
	if n < 0 {
		return -n
	}
	return n
}
func Trace(line string) map[point]int64 {
	visited := map[point]int64{}
	var p point
	var steps int64
	for _, token := range strings.Split(line, ",") {
		if len(token) < 2 {
			panic("invalid wire segment")
		}
		count, err := strconv.ParseUint(token[1:], 10, 64)
		if err != nil {
			panic(err)
		}
		var d point
		switch token[0] {
		case 'U':
			d.y = 1
		case 'D':
			d.y = -1
		case 'L':
			d.x = -1
		case 'R':
			d.x = 1
		default:
			panic("invalid direction")
		}
		for i := uint64(0); i < count; i++ {
			p.x += d.x
			p.y += d.y
			steps++
			if p != (point{}) {
				if _, ok := visited[p]; !ok {
					visited[p] = steps
				}
			}
		}
	}
	return visited
}
func Solve(text string, part int) int64 {
	lines := strings.Split(strings.TrimSpace(text), "\n")
	if len(lines) != 2 {
		panic("expected two wires")
	}
	a := Trace(strings.TrimSpace(lines[0]))
	b := Trace(strings.TrimSpace(lines[1]))
	best := int64(1<<63 - 1)
	for p, n := range a {
		if m, ok := b[p]; ok {
			v := abs(p.x) + abs(p.y)
			if part == 2 {
				v = n + m
			}
			best = min(best, v)
		}
	}
	if best == 1<<63-1 {
		panic("no intersection")
	}
	return best
}
func Check() bool {
	return Solve("R8,U5,L5,D3\nU7,R6,D4,L4", 1) == 6 && Solve("R8,U5,L5,D3\nU7,R6,D4,L4", 2) == 30 && Trace("R2,L2,R2")[point{1, 0}] == 1
}
