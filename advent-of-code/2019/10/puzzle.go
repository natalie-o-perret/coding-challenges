package puzzle

import (
	"sort"
	"strings"
)

type point struct{ x, y int64 }

func abs(n int64) int64 {
	if n < 0 {
		return -n
	}
	return n
}
func direction(a, b point) point {
	dx, dy := b.x-a.x, b.y-a.y
	x, y := abs(dx), abs(dy)
	for y != 0 {
		x, y = y, x%y
	}
	return point{dx / x, dy / x}
}
func visible(points []point, a point) int {
	dirs := map[point]bool{}
	for _, b := range points {
		if a != b {
			dirs[direction(a, b)] = true
		}
	}
	return len(dirs)
}
func Vaporize(points []point, base point, target int) int64 {
	rays := map[point][]point{}
	for _, p := range points {
		if p != base {
			d := direction(base, p)
			rays[d] = append(rays[d], p)
		}
	}
	dirs := []point{}
	distance := func(p point) int64 { return (p.x-base.x)*(p.x-base.x) + (p.y-base.y)*(p.y-base.y) }
	for d, ray := range rays {
		dirs = append(dirs, d)
		sort.Slice(ray, func(i, j int) bool { return distance(ray[i]) < distance(ray[j]) })
	}
	half := func(d point) int {
		if d.x > 0 || d.x == 0 && d.y < 0 {
			return 0
		}
		return 1
	}
	sort.Slice(dirs, func(i, j int) bool {
		a, b := dirs[i], dirs[j]
		if half(a) != half(b) {
			return half(a) < half(b)
		}
		return a.x*b.y-a.y*b.x > 0
	})
	count := 0
	for count < len(points)-1 {
		for _, d := range dirs {
			ray := rays[d]
			if len(ray) > 0 {
				p := ray[0]
				rays[d] = ray[1:]
				count++
				if count == target {
					return 100*p.x + p.y
				}
			}
		}
	}
	panic("not enough asteroids")
}
func Solve(text string, part int) int64 {
	rows := strings.Split(strings.TrimSpace(text), "\n")
	points := []point{}
	if len(rows[0]) == 0 {
		panic("empty map")
	}
	width := len(strings.TrimSpace(rows[0]))
	for y, row := range rows {
		row = strings.TrimSpace(row)
		if len(row) != width {
			panic("ragged map")
		}
		for x, c := range row {
			if c != '.' && c != '#' {
				panic("invalid map")
			}
			if c == '#' {
				points = append(points, point{int64(x), int64(y)})
			}
		}
	}
	if len(points) == 0 {
		panic("no asteroids")
	}
	base := points[0]
	best := visible(points, base)
	for _, p := range points[1:] {
		n := visible(points, p)
		if n > best {
			base = p
			best = n
		}
	}
	if part == 1 {
		return int64(best)
	}
	return Vaporize(points, base, 200)
}
func Check() bool {
	return Solve(".#..#\n.....\n#####\n....#\n...##", 1) == 8 && Vaporize([]point{{1, 1}, {1, 0}, {2, 1}, {1, 2}, {0, 1}, {1, 3}}, point{1, 1}, 5) == 103 && Vaporize([]point{{0, 0}, {2000000000, -1999999999}, {1999999999, -1999999998}}, point{0, 0}, 1) == 198000000001
}
