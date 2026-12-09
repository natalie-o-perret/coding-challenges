package day02

import (
	"strconv"
	"strings"
)

func Solve(s string, p int) string {
	total := 0
	for _, l := range strings.Split(strings.TrimSpace(s), "\n") {
		w := strings.Fields(l)
		if len(w) != 2 {
			panic("round")
		}
		a, b := int(w[0][0]-'A'), int(w[1][0]-'X')
		if a < 0 || a > 2 || b < 0 || b > 2 {
			panic("move")
		}
		m := b
		if p == 2 {
			m = (a + b + 2) % 3
		}
		score := 0
		if m == a {
			score = 3
		} else if (m-a+3)%3 == 1 {
			score = 6
		}
		total += m + 1 + score
	}
	return strconv.Itoa(total)
}
