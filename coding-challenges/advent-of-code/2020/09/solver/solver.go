package solver

import (
	"math/big"
	"strconv"
	"strings"
)

func Solve(source string, part, preamble int) string {
	lines := strings.Split(strings.TrimSpace(source), "\n")
	a := make([]int64, len(lines))
	for i, s := range lines {
		s = strings.TrimSuffix(s, "\r")
		if s == "" {
			panic("Empty number")
		}
		for _, c := range s {
			if c < '0' || c > '9' {
				panic("Invalid number")
			}
		}
		n, e := strconv.ParseInt(s, 10, 64)
		if e != nil || n <= 0 {
			panic("Invalid positive number")
		}
		a[i] = n
	}
	if preamble < 2 || len(a) <= preamble {
		panic("Not enough numbers")
	}
	var invalid int64
	for i := preamble; i < len(a); i++ {
		valid := false
		seen := map[int64]bool{}
		for _, n := range a[i-preamble : i] {
			if a[i] > n && seen[a[i]-n] {
				valid = true
				break
			}
			seen[n] = true
		}
		if !valid {
			invalid = a[i]
			break
		}
	}
	if invalid == 0 {
		panic("No invalid number")
	}
	if part == 1 {
		return strconv.FormatInt(invalid, 10)
	}
	for start := range a {
		total := big.NewInt(0)
		lo, hi := a[start], a[start]
		for end := start; end < len(a); end++ {
			n := a[end]
			total.Add(total, big.NewInt(n))
			if n < lo {
				lo = n
			}
			if n > hi {
				hi = n
			}
			cmp := total.Cmp(big.NewInt(invalid))
			if cmp == 0 && end > start {
				return new(big.Int).Add(big.NewInt(lo), big.NewInt(hi)).String()
			}
			if cmp >= 0 {
				break
			}
		}
	}
	panic("No contiguous range")
}
func Check() {
	s := "35\n20\n15\n25\n47\n40\n62\n55\n65\n95\n102\n117\n150\n182\n127\n219\n299\n277\n309\n576"
	if Solve(s, 1, 5) != "127" || Solve(s, 2, 5) != "62" || Solve("1\n2\n3\n4\n5\n10", 1, 5) != "10" {
		panic("Assertion failed")
	}
}
