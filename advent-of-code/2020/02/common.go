package day02

import (
	"regexp"
	"strconv"
	"strings"
)

func Solve(text string, part int) int64 {
	pattern := regexp.MustCompile(`^([0-9]+)-([0-9]+) ([a-z]): ([a-z]+)$`)
	var total int64
	for _, line := range strings.Split(strings.TrimSuffix(strings.ReplaceAll(text, "\r\n", "\n"), "\n"), "\n") {
		m := pattern.FindStringSubmatch(line)
		if m == nil {
			panic("invalid policy")
		}
		lo, e1 := strconv.Atoi(m[1])
		hi, e2 := strconv.Atoi(m[2])
		p := m[4]
		if e1 != nil || e2 != nil || lo < 1 || lo > hi || (part == 2 && hi > len(p)) {
			panic("invalid policy bounds")
		}
		valid := false
		if part == 1 {
			n := strings.Count(p, m[3])
			valid = lo <= n && n <= hi
		} else {
			valid = (p[lo-1] == m[3][0]) != (p[hi-1] == m[3][0])
		}
		if valid {
			total++
		}
	}
	return total
}
