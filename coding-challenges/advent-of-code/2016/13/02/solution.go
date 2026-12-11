package main

import (
	"fmt"
	"math/bits"
	"os"
	"path/filepath"
	"strconv"
	"strings"
)

func solve(favourite int64, tx, ty int, reachable bool) int {
	if favourite < 0 {
		panic("Negative favourite number")
	}
	seen := map[[2]int]bool{{1, 1}: true}
	queue := [][3]int{{1, 1, 0}}
	for head := 0; head < len(queue); head++ {
		s := queue[head]
		x, y, d := s[0], s[1], s[2]
		if !reachable && x == tx && y == ty {
			return d
		}
		if reachable && d == 50 {
			continue
		}
		for _, p := range [][2]int{{x - 1, y}, {x + 1, y}, {x, y - 1}, {x, y + 1}} {
			a, b := int64(p[0]), int64(p[1])
			if a < 0 || b < 0 || seen[p] {
				continue
			}
			if bits.OnesCount64(uint64(a*a+3*a+2*a*b+b+b*b+favourite))%2 == 0 {
				seen[p] = true
				queue = append(queue, [3]int{p[0], p[1], d + 1})
			}
		}
	}
	if !reachable {
		panic("Unreachable target")
	}
	return len(seen)
}
func main() {
	if solve(10, 7, 4, false) != 11 || solve(10, 7, 4, true) != 151 {
		panic("Assertion failed")
	}
	text, e := os.ReadFile("../input.txt")
	if e != nil {
		panic(e)
	}
	n, e := strconv.ParseInt(strings.TrimSpace(string(text)), 10, 64)
	if e != nil {
		panic(e)
	}
	cwd, e := os.Getwd()
	if e != nil {
		panic(e)
	}
	fmt.Println("Go:", solve(n, 31, 39, filepath.Base(cwd) == "02"))
}
