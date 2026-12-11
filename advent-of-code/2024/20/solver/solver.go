package solver

import "strings"

func abs(n int) int {
	if n < 0 {
		return -n
	}
	return n
}
func Solve(text string, radius, saving int) int64 {
	rows := strings.Split(strings.TrimSpace(strings.ReplaceAll(text, "\r", "")), "\n")
	h, w := len(rows), len(rows[0])
	start, end := -1, -1
	for y, row := range rows {
		if len(row) != w {
			panic("Ragged grid")
		}
		for x, c := range row {
			switch c {
			case 'S':
				if start >= 0 {
					panic("Duplicate start")
				}
				start = y*w + x
			case 'E':
				if end >= 0 {
					panic("Duplicate end")
				}
				end = y*w + x
			case '.', '#':
			default:
				panic("Invalid cell")
			}
		}
	}
	if start < 0 || end < 0 {
		panic("Missing endpoint")
	}
	distances := func(start int) []int {
		d := make([]int, h*w)
		for i := range d {
			d[i] = -1
		}
		d[start] = 0
		q := []int{start}
		for head := 0; head < len(q); head++ {
			p := q[head]
			for _, delta := range [][2]int{{1, 0}, {-1, 0}, {0, 1}, {0, -1}} {
				x, y := p%w+delta[0], p/w+delta[1]
				if x >= 0 && y >= 0 && x < w && y < h {
					v := y*w + x
					if rows[y][x] != '#' && d[v] < 0 {
						d[v] = d[p] + 1
						q = append(q, v)
					}
				}
			}
		}
		return d
	}
	ds, de := distances(start), distances(end)
	if ds[end] < 0 {
		panic("No route")
	}
	var count int64
	for p, d := range ds {
		if d < 0 {
			continue
		}
		for dx := -radius; dx <= radius; dx++ {
			for dy := -(radius - abs(dx)); dy <= radius-abs(dx); dy++ {
				x, y := p%w+dx, p/w+dy
				if dx == 0 && dy == 0 || x < 0 || y < 0 || x >= w || y >= h {
					continue
				}
				e := de[y*w+x]
				if e >= 0 && ds[end]-d-abs(dx)-abs(dy)-e >= saving {
					count++
				}
			}
		}
	}
	return count
}
