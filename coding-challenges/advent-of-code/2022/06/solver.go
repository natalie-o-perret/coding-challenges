package day06

import (
	"strconv"
	"strings"
)

func Solve(s string, p int) string {
	s = strings.TrimSpace(s)
	n := 4
	if p == 2 {
		n = 14
	}
	for i := n; i <= len(s); i++ {
		seen := map[byte]bool{}
		for j := i - n; j < i; j++ {
			seen[s[j]] = true
		}
		if len(seen) == n {
			return strconv.Itoa(i)
		}
	}
	panic("no marker")
}
