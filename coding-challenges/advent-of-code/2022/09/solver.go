package day09

import (
	"fmt"
	"strconv"
	"strings"
)

func sign(n int) int {
	if n < 0 {
		return -1
	}
	if n > 0 {
		return 1
	}
	return 0
}
func abs(n int) int {
	if n < 0 {
		return -n
	}
	return n
}
func Solve(s string, p int) string {
	n := 2
	if p == 2 {
		n = 10
	}
	rope := make([][2]int, n)
	seen := map[[2]int]bool{{0, 0}: true}
	dirs := map[string][2]int{"R": {1, 0}, "L": {-1, 0}, "U": {0, 1}, "D": {0, -1}}
	for _, l := range strings.Split(strings.TrimSpace(s), "\n") {
		var dir string
		var count int
		if _, e := fmt.Sscanf(l, "%s %d", &dir, &count); e != nil {
			panic(e)
		}
		d, ok := dirs[dir]
		if !ok || count < 0 {
			panic("motion")
		}
		for j := 0; j < count; j++ {
			rope[0][0] += d[0]
			rope[0][1] += d[1]
			for i := 1; i < n; i++ {
				a, b := rope[i-1][0]-rope[i][0], rope[i-1][1]-rope[i][1]
				if max(abs(a), abs(b)) > 1 {
					rope[i][0] += sign(a)
					rope[i][1] += sign(b)
				}
			}
			seen[rope[n-1]] = true
		}
	}
	return strconv.Itoa(len(seen))
}
