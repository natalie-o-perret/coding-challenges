package solver

import (
	"sort"
	"strconv"
	"strings"
)

const sample = "7,1\n11,1\n11,7\n9,7\n9,5\n2,5\n2,3\n7,3"
const notch = "0,0\n4,0\n4,4\n3,4\n3,1\n1,1\n1,4\n0,4"
const thin = "0,0\n3,0\n3,3\n2,3\n2,1\n1,1\n1,3\n0,3"
const neck = "0,0\n10,0\n10,10\n8,10\n8,6\n6,6\n6,4\n8,4\n8,2\n2,2\n2,4\n5,4\n5,10\n0,10"

type point struct{ x, y int64 }

func number(s string) int64 {
	if s == "" {
		panic("missing coordinate")
	}
	for _, c := range s {
		if c < '0' || c > '9' {
			panic("invalid coordinate")
		}
	}
	v, err := strconv.ParseInt(s, 10, 64)
	if err != nil || v > 1000000000 {
		panic("coordinate bound")
	}
	return v
}
func axis(values []int64) ([]int64, map[int64]int) {
	sort.Slice(values, func(i, j int) bool { return values[i] < values[j] })
	result := []int64{values[0] - 1}
	index := map[int64]int{}
	for _, v := range values {
		if _, ok := index[v]; ok {
			continue
		}
		if v > result[len(result)-1]+1 {
			result = append(result, result[len(result)-1]+1)
		}
		index[v] = len(result)
		result = append(result, v)
	}
	return append(result, values[len(values)-1]+1), index
}
func abs(v int64) int64 {
	if v < 0 {
		return -v
	}
	return v
}
func Solve(source string, filled bool) int64 {
	lines := strings.Split(strings.TrimSpace(source), "\n")
	if len(lines) < 2 || len(lines) > 2000 {
		panic("red tile count")
	}
	points := make([]point, len(lines))
	seen := map[point]bool{}
	for i, line := range lines {
		pair := strings.Split(strings.TrimSuffix(line, "\r"), ",")
		if len(pair) != 2 {
			panic("expected x,y")
		}
		p := point{number(pair[0]), number(pair[1])}
		if seen[p] {
			panic("duplicate red tile")
		}
		seen[p] = true
		points[i] = p
	}
	valid := func(a, b point) bool { return true }
	n := len(points)
	if filled {
		if n < 4 {
			panic("expected polygon")
		}
		for i, a := range points {
			b := points[(i+1)%n]
			if a.x != b.x && a.y != b.y {
				panic("nonorthogonal edge")
			}
			for j := 0; j < i; j++ {
				c, d := points[j], points[(j+1)%n]
				l, r := max(min(a.x, b.x), min(c.x, d.x)), min(max(a.x, b.x), max(c.x, d.x))
				t, bottom := max(min(a.y, b.y), min(c.y, d.y)), min(max(a.y, b.y), max(c.y, d.y))
				adjacent := i == j+1 || (j == 0 && i == n-1)
				if l <= r && t <= bottom && (!adjacent || l != r || t != bottom) {
					panic("self intersection")
				}
			}
		}
		xs, ys := make([]int64, n), make([]int64, n)
		for i, p := range points {
			xs[i] = p.x
			ys[i] = p.y
		}
		xs, xi := axis(xs)
		ys, yi := axis(ys)
		w, h := len(xs), len(ys)
		if w*h > 4000000 {
			panic("compressed grid bound")
		}
		grid := make([]byte, w*h)
		for i, a := range points {
			b := points[(i+1)%n]
			for y := min(yi[a.y], yi[b.y]); y <= max(yi[a.y], yi[b.y]); y++ {
				for x := min(xi[a.x], xi[b.x]); x <= max(xi[a.x], xi[b.x]); x++ {
					grid[y*w+x] = 1
				}
			}
		}
		crossings := make([]int, 0, n)
		for row := 0; row < h; row++ {
			crossings = crossings[:0]
			for i, a := range points {
				b := points[(i+1)%n]
				if a.x == b.x && min(yi[a.y], yi[b.y]) <= row && row < max(yi[a.y], yi[b.y]) {
					crossings = append(crossings, xi[a.x])
				}
			}
			sort.Ints(crossings)
			if len(crossings)%2 != 0 {
				panic("odd scanline crossings")
			}
			for i := 0; i < len(crossings); i += 2 {
				for col := crossings[i]; col <= crossings[i+1]; col++ {
					grid[row*w+col] = 1
				}
			}
		}
		stride := w + 1
		prefix := make([]int, (h+1)*stride)
		for y := 0; y < h; y++ {
			for x := 0; x < w; x++ {
				outside := 0
				if grid[y*w+x] == 0 {
					outside = 1
				}
				prefix[(y+1)*stride+x+1] = outside + prefix[y*stride+x+1] + prefix[(y+1)*stride+x] - prefix[y*stride+x]
			}
		}
		valid = func(a, b point) bool {
			l, r := min(xi[a.x], xi[b.x]), max(xi[a.x], xi[b.x])
			t, bottom := min(yi[a.y], yi[b.y]), max(yi[a.y], yi[b.y])
			return prefix[(bottom+1)*stride+r+1]-prefix[t*stride+r+1]-prefix[(bottom+1)*stride+l]+prefix[t*stride+l] == 0
		}
	}
	var best int64
	for i, a := range points {
		for _, b := range points[:i] {
			area := (abs(a.x-b.x) + 1) * (abs(a.y-b.y) + 1)
			if area > best && valid(a, b) {
				best = area
			}
		}
	}
	return best
}
func SelfTest() {
	if Solve(neck, false) != 121 || Solve(neck, true) != 42 {
		panic("narrow-neck assertion failed")
	}
	if Solve(sample, false) != 50 || Solve(sample, true) != 24 || Solve(notch, false) != 25 || Solve(notch, true) != 10 || Solve(thin, true) != 16 || Solve("0,0\n1000000000,0\n1000000000,1000000000\n0,1000000000", true) != 1000000002000000001 {
		panic("rectangle assertion failed")
	}
}
