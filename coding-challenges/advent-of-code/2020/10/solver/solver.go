package solver

import (
	"math"
	"math/big"
	"sort"
	"strconv"
	"strings"
)

func Solve(source string, part int) string {
	a := []int64{0}
	for _, s := range strings.Split(strings.TrimSpace(source), "\n") {
		s = strings.TrimSuffix(s, "\r")
		if s == "" {
			panic("Empty adapter")
		}
		for _, c := range s {
			if c < '0' || c > '9' {
				panic("Invalid adapter")
			}
		}
		n, e := strconv.ParseInt(s, 10, 64)
		if e != nil || n <= 0 || n > math.MaxInt64-3 {
			panic("Invalid adapter")
		}
		a = append(a, n)
	}
	sort.Slice(a, func(i, j int) bool { return a[i] < a[j] })
	a = append(a, a[len(a)-1]+3)
	ones, threes := 0, 0
	for i := 1; i < len(a); i++ {
		gap := a[i] - a[i-1]
		if gap <= 0 || gap > 3 {
			panic("Duplicate or disconnected adapter")
		}
		if gap == 1 {
			ones++
		}
		if gap == 3 {
			threes++
		}
	}
	if part == 1 {
		return new(big.Int).Mul(big.NewInt(int64(ones)), big.NewInt(int64(threes))).String()
	}
	ways := make([]*big.Int, len(a))
	ways[0] = big.NewInt(1)
	for i := 1; i < len(a); i++ {
		ways[i] = big.NewInt(0)
		for j := i - 1; j >= 0 && a[i]-a[j] <= 3; j-- {
			ways[i].Add(ways[i], ways[j])
		}
	}
	return ways[len(a)-1].String()
}
func Check() {
	s := "16\n10\n15\n5\n1\n11\n7\n19\n6\n12\n4"
	if Solve(s, 1) != "35" || Solve(s, 2) != "8" || Solve("3", 2) != "1" {
		panic("Assertion failed")
	}
}
