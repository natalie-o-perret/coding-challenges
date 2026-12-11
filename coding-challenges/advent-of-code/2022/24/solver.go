package day24

import (
	"strconv"
	"strings"
)

func mod(a, b int) int { return (a%b + b) % b }
func Solve(s string, p int) string {
	grid := strings.Fields(s)
	h, w := len(grid)-2, len(grid[0])-2
	if h <= 0 || w <= 0 {
		panic("valley")
	}
	for _, row := range grid {
		if len(row) != w+2 {
			panic("grid")
		}
	}
	start, end := [2]int{strings.IndexByte(grid[0], '.') - 1, -1}, [2]int{strings.IndexByte(grid[h+1], '.') - 1, h}
	a, b := h, w
	for b != 0 {
		a, b = b, a%b
	}
	period := h / a * w
	hazards := [][4]int{}
	dirs := map[byte][2]int{'>': {1, 0}, '<': {-1, 0}, 'v': {0, 1}, '^': {0, -1}}
	for y := 0; y < h; y++ {
		for x := 0; x < w; x++ {
			if d, ok := dirs[grid[y+1][x+1]]; ok {
				hazards = append(hazards, [4]int{x, y, d[0], d[1]})
			}
		}
	}
	blocked := make([]map[[2]int]bool, period)
	for t := range blocked {
		blocked[t] = map[[2]int]bool{}
		for _, v := range hazards {
			blocked[t][[2]int{mod(v[0]+v[2]*t, w), mod(v[1]+v[3]*t, h)}] = true
		}
	}
	travel := func(a, b [2]int, time int) int {
		q := [][3]int{{a[0], a[1], time}}
		seen := map[[3]int]bool{{a[0], a[1], time % period}: true}
		for len(q) > 0 {
			v := q[0]
			q = q[1:]
			if [2]int{v[0], v[1]} == b {
				return v[2]
			}
			t := v[2] + 1
			for _, d := range [][2]int{{0, 0}, {1, 0}, {-1, 0}, {0, 1}, {0, -1}} {
				n := [2]int{v[0] + d[0], v[1] + d[1]}
				key := [3]int{n[0], n[1], t % period}
				if (n == a || n == b || n[0] >= 0 && n[0] < w && n[1] >= 0 && n[1] < h) && !blocked[t%period][n] && !seen[key] {
					seen[key] = true
					q = append(q, [3]int{n[0], n[1], t})
				}
			}
		}
		panic("unreachable endpoint")
	}
	first := travel(start, end, 0)
	if p == 1 {
		return strconv.Itoa(first)
	}
	return strconv.Itoa(travel(start, end, travel(end, start, first)))
}
