package solver

import (
	"fmt"
	"strconv"
	"strings"
)

type Point struct{ X, Y int }

func Distance(points []Point, n, prefix int) int {
	blocked := make([]bool, n*n)
	for _, p := range points[:prefix] {
		blocked[p.Y*n+p.X] = true
	}
	if blocked[0] || blocked[n*n-1] {
		return -1
	}
	d := make([]int, n*n)
	for i := range d {
		d[i] = -1
	}
	d[0] = 0
	q := []int{0}
	for head := 0; head < len(q); head++ {
		p := q[head]
		if p == n*n-1 {
			return d[p]
		}
		for _, delta := range []Point{{1, 0}, {-1, 0}, {0, 1}, {0, -1}} {
			x, y := p%n+delta.X, p/n+delta.Y
			if x >= 0 && y >= 0 && x < n && y < n {
				v := y*n + x
				if !blocked[v] && d[v] < 0 {
					d[v] = d[p] + 1
					q = append(q, v)
				}
			}
		}
	}
	return -1
}
func Solve(text string, part, n, prefix int) string {
	points := []Point{}
	for _, line := range strings.Split(strings.TrimSpace(text), "\n") {
		p := strings.Split(strings.TrimSpace(line), ",")
		if len(p) != 2 {
			panic("Invalid coordinate")
		}
		x, e := strconv.Atoi(p[0])
		if e != nil {
			panic(e)
		}
		y, e := strconv.Atoi(p[1])
		if e != nil {
			panic(e)
		}
		if x < 0 || y < 0 || x >= n || y >= n {
			panic("Out of bounds")
		}
		points = append(points, Point{x, y})
	}
	if part == 1 {
		if prefix > len(points) {
			prefix = len(points)
		}
		return strconv.Itoa(Distance(points, n, prefix))
	}
	if Distance(points, n, len(points)) >= 0 {
		panic("No blocking byte")
	}
	lo, hi := 0, len(points)
	for hi-lo > 1 {
		mid := (lo + hi) / 2
		if Distance(points, n, mid) < 0 {
			hi = mid
		} else {
			lo = mid
		}
	}
	return fmt.Sprintf("%d,%d", points[hi-1].X, points[hi-1].Y)
}
