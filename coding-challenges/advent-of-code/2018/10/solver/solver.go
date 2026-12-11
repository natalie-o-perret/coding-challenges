package solver

import (
	"fmt"
	"math/big"
	"regexp"
	"sort"
	"strconv"
	"strings"
)

type Point [4]int64

var pattern = regexp.MustCompile(`^position=<\s*(-?\d+),\s*(-?\d+)>\s+velocity=<\s*(-?\d+),\s*(-?\d+)>$`)

func Parse(text string) []Point {
	points := []Point{}
	for _, line := range strings.Split(strings.TrimSpace(text), "\n") {
		m := pattern.FindStringSubmatch(strings.TrimSpace(line))
		if m == nil {
			panic("Invalid point")
		}
		// shortcut: positions <=10^12 and velocities <=10^6, use big integers for larger skies.
		var p Point
		for i := 0; i < 4; i++ {
			n, e := strconv.ParseInt(m[i+1], 10, 64)
			if e != nil {
				panic(e)
			}
			limit := int64(1000000000000)
			if i >= 2 {
				limit = 1000000
			}
			if n < -limit || n > limit {
				panic("Coordinate bound: position 10^12, velocity 10^6")
			}
			p[i] = n
		}
		points = append(points, p)
	}
	return points
}
func Bounds(points []Point, t int64) (int64, int64, int64, int64) {
	x0, x1, y0, y1 := points[0][0]+points[0][2]*t, points[0][0]+points[0][2]*t, points[0][1]+points[0][3]*t, points[0][1]+points[0][3]*t
	for _, p := range points {
		x, y := p[0]+p[2]*t, p[1]+p[3]*t
		x0 = min(x0, x)
		x1 = max(x1, x)
		y0 = min(y0, y)
		y1 = max(y1, y)
	}
	return x0, x1, y0, y1
}
func area(p []Point, t int64) *big.Int {
	x0, x1, y0, y1 := Bounds(p, t)
	return new(big.Int).Mul(big.NewInt(x1-x0+1), big.NewInt(y1-y0+1))
}
func floor(a, b int64) int64 {
	q, r := a/b, a%b
	if r != 0 && (r < 0) != (b < 0) {
		q--
	}
	return q
}
func Alignment(points []Point) int64 {
	cuts := map[int64]bool{0: true}
	for _, p := range points {
		for _, q := range points {
			for axis := 0; axis < 2; axis++ {
				dv := p[axis+2] - q[axis+2]
				if dv != 0 {
					t := floor(q[axis]-p[axis], dv)
					if t >= 0 {
						cuts[t] = true
						cuts[t+1] = true
					}
				}
			}
		}
	}
	sorted := []int64{}
	for t := range cuts {
		sorted = append(sorted, t)
	}
	sort.Slice(sorted, func(i, j int) bool { return sorted[i] < sorted[j] })
	for i := 1; i < len(sorted); i++ {
		lo, hi := sorted[i-1], sorted[i]
		if hi-lo <= 2 {
			continue
		}
		a0, a1, a2 := area(points, lo), area(points, lo+1), area(points, lo+2)
		a := new(big.Int).Add(new(big.Int).Sub(a2, new(big.Int).Mul(big.NewInt(2), a1)), a0)
		a.Quo(a, big.NewInt(2))
		b := new(big.Int).Sub(new(big.Int).Sub(a1, a0), a)
		if a.Sign() > 0 {
			den := new(big.Int).Mul(big.NewInt(2), a)
			v := new(big.Int).Div(new(big.Int).Neg(b), den)
			if v.IsInt64() {
				off := v.Int64()
				for _, d := range []int64{off, off + 1} {
					cuts[max(lo, min(hi, lo+d))] = true
				}
			}
		}
	}
	best := int64(0)
	bestArea := area(points, 0)
	for t := range cuts {
		v := area(points, t)
		c := v.Cmp(bestArea)
		if c < 0 || c == 0 && t < best {
			best = t
			bestArea = v
		}
	}
	return best
}
func Render(points []Point, t int64) string {
	x0, x1, y0, y1 := Bounds(points, t)
	occupied := map[[2]int64]bool{}
	for _, p := range points {
		occupied[[2]int64{p[0] + p[2]*t, p[1] + p[3]*t}] = true
	}
	var output strings.Builder
	for y := y0; y <= y1; y++ {
		if y > y0 {
			output.WriteByte('\n')
		}
		for x := x0; x <= x1; x++ {
			if occupied[[2]int64{x, y}] {
				output.WriteByte('#')
			} else {
				output.WriteByte('.')
			}
		}
	}
	return output.String()
}
func Checks() {
	if Alignment([]Point{{0, 0, 0, 0}, {4, 40, -1, -2}}) != 20 {
		panic("Global minimum assertion")
	}
	p := []Point{{0, 0, 1, 0}, {2000000000, 0, -1, 0}}
	if Alignment(p) != 1000000000 || Render(p, 1000000000) != "#" {
		panic("Alignment assertion")
	}
	if Alignment([]Point{{0, 0, 0, 0}, {2, 2, 0, 0}}) != 0 {
		panic(fmt.Errorf("stationary assertion"))
	}
}
