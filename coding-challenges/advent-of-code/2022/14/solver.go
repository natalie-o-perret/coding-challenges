package day14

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
func Solve(s string, p int) string {
	blocked := map[[2]int]bool{}
	bottom := 0
	for _, l := range strings.Split(strings.TrimSpace(s), "\n") {
		points := [][2]int{}
		for _, v := range strings.Split(l, " -> ") {
			var x, y int
			if _, e := fmt.Sscanf(v, "%d,%d", &x, &y); e != nil {
				panic(e)
			}
			points = append(points, [2]int{x, y})
		}
		for i := 1; i < len(points); i++ {
			a, b := points[i-1], points[i]
			if a[0] != b[0] && a[1] != b[1] {
				panic("diagonal rock")
			}
			d := [2]int{sign(b[0] - a[0]), sign(b[1] - a[1])}
			for {
				blocked[a] = true
				bottom = max(bottom, a[1])
				if a == b {
					break
				}
				a[0] += d[0]
				a[1] += d[1]
			}
		}
	}
	floor, count := bottom+2, 0
	for !blocked[[2]int{500, 0}] {
		x, y := 500, 0
		for {
			if p == 1 && y > bottom {
				return strconv.Itoa(count)
			}
			moved := false
			for _, a := range []int{x, x - 1, x + 1} {
				if y+1 < floor && !blocked[[2]int{a, y + 1}] {
					x, y = a, y+1
					moved = true
					break
				}
			}
			if !moved {
				blocked[[2]int{x, y}] = true
				count++
				break
			}
		}
	}
	return strconv.Itoa(count)
}
