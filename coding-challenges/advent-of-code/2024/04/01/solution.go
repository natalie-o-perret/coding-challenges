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
	at := func(x, y int) byte {
		if x >= 0 && x < w && y >= 0 && y < h {
			return g[y][x]
		}
		return '.'
	}
	pair := func(a, b byte) bool { return a == 'M' && b == 'S' || a == 'S' && b == 'M' }
	total := int64(0)
	for y := 0; y < h; y++ {
		for x := 0; x < w; x++ {
			if part2 {
				if at(x, y) == 'A' && pair(at(x-1, y-1), at(x+1, y+1)) && pair(at(x+1, y-1), at(x-1, y+1)) {
					total++
				}
			} else {
				for dy := -1; dy <= 1; dy++ {
					for dx := -1; dx <= 1; dx++ {
						if dx == 0 && dy == 0 {
							continue
						}
						ok := true
						for i, c := range []byte("XMAS") {
							if at(x+i*dx, y+i*dy) != c {
								ok = false
								break
							}
						}
						if ok {
							total++
						}
					}
				}
			}
		}
	}
	return total
}

func main() {
	if solve("XMAS...\nMM.....\nA.A....\nS..S...\n....M.S\n.....A.\n....M.S\n", false) != 3 || solve("XMAS...\nMM.....\nA.A....\nS..S...\n....M.S\n.....A.\n....M.S\n", true) != 1 {
		panic("example assertion failed")
	}
	s, e := os.ReadFile("../input.txt")
	if e != nil {
		panic(e)
	}
	fmt.Printf("Go: %d\n", solve(string(s), false))
}
