package main

import (
	"fmt"
	"os"
	"strconv"
	"strings"
)

func number(s string) int {
	n, e := strconv.Atoi(s)
	if e != nil || n < 0 {
		panic("invalid number")
	}
	return n
}
func abs(n int) int {
	if n < 0 {
		return -n
	}
	return n
}
func solve(s string, part int) string {

	x, y, d, first := 0, 0, 0, -1
	seen := map[[2]int]bool{{0, 0}: true}
	for _, t := range strings.Split(strings.TrimSpace(s), ",") {
		t = strings.TrimSpace(t)
		if len(t) < 2 || (t[0] != 'L' && t[0] != 'R') {
			panic("invalid turn")
		}
		n := number(t[1:])
		if t[0] == 'R' {
			d = (d + 1) % 4
		} else {
			d = (d + 3) % 4
		}
		dx, dy := [4]int{0, 1, 0, -1}[d], [4]int{1, 0, -1, 0}[d]
		for i := 0; i < n; i++ {
			x += dx
			y += dy
			p := [2]int{x, y}
			if seen[p] && first < 0 {
				first = abs(x) + abs(y)
			}
			seen[p] = true
		}
	}
	if part == 2 {
		if first < 0 {
			panic("no repeated location")
		}
		return strconv.Itoa(first)
	}
	return strconv.Itoa(abs(x) + abs(y))

}

func main() {
	expected := []string{"8", "4"}
	if solve("R8, R4, R4, R8", 1) != expected[1-1] {
		panic("sample")
	}
	b, e := os.ReadFile("../input.txt")
	if e != nil {
		panic(e)
	}
	fmt.Println("Go: " + solve(string(b), 1))
}
