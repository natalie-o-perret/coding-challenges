package main

import (
	"fmt"
	"os"
	"strings"
)

func grid(s string) []string {
	g := strings.Split(strings.TrimRight(strings.ReplaceAll(s, "\r", ""), "\n"), "\n")
	if len(g[0]) == 0 {
		panic("empty grid")
	}
	for _, r := range g {
		if len(r) != len(g[0]) {
			panic("ragged grid")
		}
	}
	return g
}
func solve(source string, part2 bool) int64 {
	g := grid(source)
	h, w := len(g), len(g[0])
	groups := map[byte][][2]int{}
	found := map[[2]int]bool{}
	for y, r := range g {
		for x, c := range []byte(r) {
			if c != '.' {
				groups[c] = append(groups[c], [2]int{x, y})
			}
		}
	}
	for _, points := range groups {
		for _, a := range points {
			for _, b := range points {
				if a == b {
					continue
				}
				dx, dy := b[0]-a[0], b[1]-a[1]
				if part2 {
					u, v := dx, dy
					if u < 0 {
						u = -u
					}
					if v < 0 {
						v = -v
					}
					for v != 0 {
						u, v = v, u%v
					}
					dx /= u
					dy /= u
				}
				x, y := a[0], a[1]
				if !part2 {
					x -= dx
					y -= dy
				}
				for x >= 0 && x < w && y >= 0 && y < h {
					found[[2]int{x, y}] = true
					if !part2 {
						break
					}
					x -= dx
					y -= dy
				}
			}
		}
	}
	return int64(len(found))
}

func main() {
	if solve("A....\n.....\n..A..\n.....\n....A\n", false) != 2 || solve("A....\n.....\n..A..\n.....\n....A\n", true) != 5 {
		panic("example assertion failed")
	}
	s, e := os.ReadFile("../input.txt")
	if e != nil {
		panic(e)
	}
	fmt.Printf("Go: %d\n", solve(string(s), false))
}
