package day01

import (
	"sort"
	"strconv"
	"strings"
)

func Solve(s string, p int) string {
	v := []int{}
	for _, g := range strings.Split(strings.TrimSpace(s), "\n\n") {
		n := 0
		for _, x := range strings.Fields(g) {
			a, e := strconv.Atoi(x)
			if e != nil {
				panic(e)
			}
			n += a
		}
		v = append(v, n)
	}
	sort.Ints(v)
	n := 1
	if p == 2 {
		n = 3
	}
	total := 0
	for i := len(v) - 1; i >= 0 && n > 0; i-- {
		total += v[i]
		n--
	}
	return strconv.Itoa(total)
}
