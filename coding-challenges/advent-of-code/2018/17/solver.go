package puzzle

import (
	"regexp"
	"strconv"
	"strings"
)

type point struct{ x, y int }

func Solve(source string) (int, int) {
	clay := map[point]bool{}
	pattern := regexp.MustCompile(`^([xy])=(\d+), ([xy])=(\d+)\.\.(\d+)$`)
	ymin, ymax := int(^uint(0)>>1), 0
	for _, line := range strings.Split(strings.TrimSpace(source), "\n") {
		m := pattern.FindStringSubmatch(strings.TrimSuffix(line, "\r"))
		if m == nil || m[1] == m[3] {
			panic("Invalid vein")
		}
		parse := func(s string) int {
			v, e := strconv.Atoi(s)
			if e != nil {
				panic(e)
			}
			return v
		}
		f, lo, hi := parse(m[2]), parse(m[4]), parse(m[5])
		if lo > hi {
			panic("Reversed vein")
		}
		for n := lo; n <= hi; n++ {
			p := point{f, n}
			if m[1] == "y" {
				p = point{n, f}
			}
			clay[p] = true
			ymin = min(ymin, p.y)
			ymax = max(ymax, p.y)
		}
	}
	flow, settled := map[point]bool{}, map[point]bool{}
	var fill func(int, int) bool
	fill = func(x, y int) bool {
		if y > ymax {
			return false
		}
		p := point{x, y}
		if clay[p] || settled[p] {
			return true
		}
		flow[p] = true
		if !fill(x, y+1) {
			return false
		}
		scan := func(direction int) (int, bool) {
			n := x
			for {
				if clay[point{n + direction, y}] {
					return n, true
				}
				n += direction
				flow[point{n, y}] = true
				if !fill(n, y+1) {
					return n, false
				}
			}
		}
		left, lc := scan(-1)
		right, rc := scan(1)
		if lc && rc {
			for n := left; n <= right; n++ {
				settled[point{n, y}] = true
			}
		}
		return lc && rc
	}
	fill(500, 0)
	count := func(cells map[point]bool) int {
		n := 0
		for p := range cells {
			if p.y >= ymin && p.y <= ymax {
				n++
			}
		}
		return n
	}
	return count(flow), count(settled)
}
func Check() {
	a, b := Solve("x=495, y=2..7\ny=7, x=495..501\nx=501, y=3..7\nx=498, y=2..4\nx=506, y=1..2\nx=498, y=10..13\nx=504, y=10..13\ny=13, x=498..504")
	c, d := Solve("y=2, x=499..501")
	e, f := Solve("x=499, y=1..3\nx=501, y=1..3\ny=3, x=499..501")
	g, h := Solve("x=498, y=1..2\nx=501, y=1..3\ny=3, x=500..501")
	if a != 57 || b != 29 || c != 2 || d != 0 || e != 8 || f != 2 || g != 4 || h != 0 {
		panic("Self-check failed")
	}
}
