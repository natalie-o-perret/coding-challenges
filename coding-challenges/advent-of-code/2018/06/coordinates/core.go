package coordinates

import (
	"sort"
	"strconv"
	"strings"
)

func abs(x int64) int64 {
	if x < 0 {
		return -x
	}
	return x
}
func Solve(source string, part int, threshold int64) int64 {
	ps := [][2]int64{}
	seen := map[[2]int64]bool{}
	for _, line := range strings.Split(source, "\n") {
		if strings.TrimSpace(line) == "" {
			continue
		}
		f := strings.Split(line, ",")
		if len(f) != 2 {
			panic("Invalid coordinate")
		}
		var p [2]int64
		for i := range p {
			v, e := strconv.ParseInt(strings.TrimSpace(f[i]), 10, 64)
			if e != nil || v < -1000000000 || v > 1000000000 {
				panic("Invalid coordinate")
			}
			p[i] = v
		}
		if seen[p] {
			panic("Duplicate coordinate")
		}
		seen[p] = true
		ps = append(ps, p)
	}
	if len(ps) == 0 {
		panic("Missing coordinates")
	}
	xs := []int64{}
	ys := []int64{}
	for _, p := range ps {
		xs = append(xs, p[0])
		ys = append(ys, p[1])
	}
	sort.Slice(xs, func(i, j int) bool { return xs[i] < xs[j] })
	sort.Slice(ys, func(i, j int) bool { return ys[i] < ys[j] })
	xmin, xmax, ymin, ymax := xs[0], xs[len(xs)-1], ys[0], ys[len(ys)-1]
	if part == 1 {
		areas := make([]int64, len(ps))
		inf := make([]bool, len(ps))
		for y := ymin; y <= ymax; y++ {
			for x := xmin; x <= xmax; x++ {
				best, owner := int64(1<<63-1), -1
				for i, p := range ps {
					d := abs(x-p[0]) + abs(y-p[1])
					if d < best {
						best = d
						owner = i
					} else if d == best {
						owner = -1
					}
				}
				if owner >= 0 {
					areas[owner]++
					if x == xmin || x == xmax || y == ymin || y == ymax {
						inf[owner] = true
					}
				}
			}
		}
		var best int64
		for i, a := range areas {
			if !inf[i] && a > best {
				best = a
			}
		}
		return best
	}
	var minimum int64
	for _, p := range ps {
		minimum += abs(p[0]-xs[len(ps)/2]) + abs(p[1]-ys[len(ps)/2])
	}
	if threshold <= minimum {
		return 0
	}
	margin := (threshold - 1) / int64(len(ps))
	yc := []int64{}
	for y := ymin - margin; y <= ymax+margin; y++ {
		var c int64
		for _, p := range ys {
			c += abs(y - p)
		}
		yc = append(yc, c)
	}
	sort.Slice(yc, func(i, j int) bool { return yc[i] < yc[j] })
	var total int64
	for x := xmin - margin; x <= xmax+margin; x++ {
		var c int64
		for _, p := range xs {
			c += abs(x - p)
		}
		total += int64(sort.Search(len(yc), func(i int) bool { return yc[i] >= threshold-c }))
	}
	return total
}
