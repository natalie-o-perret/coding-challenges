package robots

import (
	"regexp"
	"strconv"
	"strings"
)

var pattern = regexp.MustCompile(`^p=(-?\d+),(-?\d+) v=(-?\d+),(-?\d+)$`)

func mod(a, b int64) int64 { return (a%b + b) % b }
func Solve(source string, tree bool, w, h int64) int64 {
	robots := [][4]int64{}
	for _, line := range strings.Split(strings.TrimSpace(source), "\n") {
		m := pattern.FindStringSubmatch(strings.TrimSuffix(line, "\r"))
		if m == nil {
			panic("Invalid robot")
		}
		var r [4]int64
		for i := range r {
			v, e := strconv.ParseInt(m[i+1], 10, 64)
			if e != nil {
				panic(e)
			}
			r[i] = v
		}
		r[0] = mod(r[0], w)
		r[1] = mod(r[1], h)
		r[2] = mod(r[2], w)
		r[3] = mod(r[3], h)
		robots = append(robots, r)
	}
	if tree {
		a, b := w, h
		for b != 0 {
			a, b = b, a%b
		}
		best, bestScore, bestUnique := int64(0), -int(^uint(0)>>1), 0
		for t := int64(0); t < w/a*h; t++ {
			points := map[[2]int64]bool{}
			for _, r := range robots {
				points[[2]int64{mod(r[0]+t*r[2], w), mod(r[1]+t*r[3], h)}] = true
			}
			score := -4 * (len(robots) - len(points))
			for p := range points {
				if points[[2]int64{p[0] + 1, p[1]}] {
					score++
				}
				if points[[2]int64{p[0], p[1] + 1}] {
					score++
				}
			}
			if score > bestScore || score == bestScore && len(points) > bestUnique {
				best, bestScore, bestUnique = t, score, len(points)
			}
		}
		return best
	}
	q := [4]int64{}
	for _, r := range robots {
		x, y := mod(r[0]+100*r[2], w), mod(r[1]+100*r[3], h)
		if x != w/2 && y != h/2 {
			i := 0
			if x > w/2 {
				i++
			}
			if y > h/2 {
				i += 2
			}
			q[i]++
		}
	}
	return q[0] * q[1] * q[2] * q[3]
}
