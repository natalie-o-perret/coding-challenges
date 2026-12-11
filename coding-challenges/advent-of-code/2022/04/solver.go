package day04

import (
	"fmt"
	"strconv"
	"strings"
)

func Solve(s string, p int) string {
	total := 0
	for _, l := range strings.Fields(s) {
		var a, b, c, d int
		n, e := fmt.Sscanf(l, "%d-%d,%d-%d", &a, &b, &c, &d)
		if e != nil || n != 4 || a > b || c > d {
			panic("range")
		}
		ok := a <= c && d <= b || c <= a && b <= d
		if p == 2 {
			ok = max(a, c) <= min(b, d)
		}
		if ok {
			total++
		}
	}
	return strconv.Itoa(total)
}
