package day18

import (
	"fmt"
	"strconv"
	"strings"
)

func Solve(s string, p int) string {
	cubes := map[[3]int]bool{}
	lo, hi := [3]int{}, [3]int{}
	first := true
	for _, l := range strings.Fields(s) {
		v := [3]int{}
		if n, e := fmt.Sscanf(l, "%d,%d,%d", &v[0], &v[1], &v[2]); e != nil || n != 3 {
			panic("cube")
		}
		cubes[v] = true
		for i := 0; i < 3; i++ {
			if first {
				lo[i] = v[i] - 1
				hi[i] = v[i] + 1
			} else {
				lo[i] = min(lo[i], v[i]-1)
				hi[i] = max(hi[i], v[i]+1)
			}
		}
		first = false
	}
	if first {
		panic("empty cubes")
	}
	neighbours := func(v [3]int) [][3]int {
		out := [][3]int{}
		for i := 0; i < 3; i++ {
			for _, d := range []int{-1, 1} {
				n := v
				n[i] += d
				out = append(out, n)
			}
		}
		return out
	}
	area := 0
	if p == 1 {
		for v := range cubes {
			for _, n := range neighbours(v) {
				if !cubes[n] {
					area++
				}
			}
		}
	} else {
		q := [][3]int{lo}
		seen := map[[3]int]bool{lo: true}
		for len(q) > 0 {
			v := q[0]
			q = q[1:]
			for _, n := range neighbours(v) {
				if cubes[n] {
					area++
					continue
				}
				inside := true
				for i := 0; i < 3; i++ {
					inside = inside && lo[i] <= n[i] && n[i] <= hi[i]
				}
				if inside && !seen[n] {
					seen[n] = true
					q = append(q, n)
				}
			}
		}
	}
	return strconv.Itoa(area)
}
