package solver

import (
	"strconv"
	"strings"
)

func Solve(source string, turn int) string {
	if turn < 1 || turn >= 1<<31 {
		panic("Invalid turn")
	}
	start := []int{}
	for _, s := range strings.Split(strings.TrimSpace(source), ",") {
		if s == "" {
			panic("Empty number")
		}
		for _, c := range s {
			if c < '0' || c > '9' {
				panic("Invalid number")
			}
		}
		n, e := strconv.ParseUint(s, 10, 31)
		if e != nil {
			panic(e)
		}
		start = append(start, int(n))
	}
	if turn <= len(start) {
		return strconv.Itoa(start[turn-1])
	}
	last := make([]int32, turn)
	overflow := map[int]int32{}
	for i, n := range start[:len(start)-1] {
		if n < turn {
			last[n] = int32(i + 1)
		} else {
			overflow[n] = int32(i + 1)
		}
	}
	n := start[len(start)-1]
	for i := len(start); i < turn; i++ {
		var p int32
		if n < turn {
			p = last[n]
			last[n] = int32(i)
		} else {
			p = overflow[n]
			overflow[n] = int32(i)
		}
		if p == 0 {
			n = 0
		} else {
			n = i - int(p)
		}
	}
	return strconv.Itoa(n)
}
func Check() {
	if Solve("0,3,6", 2020) != "436" || Solve("1,3,2", 2020) != "1" || Solve("1,2,1", 4) != "2" || Solve("99999,0", 3) != "0" {
		panic("Assertion failed")
	}
}
