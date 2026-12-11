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
	start := [2]int{}
	count := 0
	for y, r := range g {
		for x, c := range []byte(r) {
			if c == '^' {
				start = [2]int{x, y}
				count++
			} else if c != '.' && c != '#' {
				panic("invalid cell")
			}
		}
	}
	if count != 1 {
		panic("expected one guard")
	}
	dirs := [4][2]int{{0, -1}, {1, 0}, {0, 1}, {-1, 0}}
	walk := func(block [2]int) (bool, map[[2]int]bool) {
		x, y, d := start[0], start[1], 0
		seen := map[[3]int]bool{}
		visited := map[[2]int]bool{}
		for x >= 0 && x < w && y >= 0 && y < h {
			state := [3]int{x, y, d}
			if seen[state] {
				return true, visited
			}
			seen[state] = true
			visited[[2]int{x, y}] = true
			nx, ny := x+dirs[d][0], y+dirs[d][1]
			if block == [2]int{nx, ny} || nx >= 0 && nx < w && ny >= 0 && ny < h && g[ny][nx] == '#' {
				d = (d + 1) % 4
			} else {
				x, y = nx, ny
			}
		}
		return false, visited
	}
	loop, visited := walk([2]int{-1, -1})
	if !part2 {
		return int64(len(visited))
	}
	total := int64(0)
	for y, r := range g {
		for x, c := range []byte(r) {
			if c != '.' {
				continue
			}
			p := [2]int{x, y}
			loops := loop
			if visited[p] {
				loops, _ = walk(p)
			}
			if loops {
				total++
			}
		}
	}
	return total
}

func main() {
	if solve("......\n.#..#.\n.....#\n.^.#..\n#.....\n...#..\n", false) != 8 || solve("......\n.#..#.\n.....#\n.^.#..\n#.....\n...#..\n", true) != 2 {
		panic("example assertion failed")
	}
	s, e := os.ReadFile("../input.txt")
	if e != nil {
		panic(e)
	}
	fmt.Printf("Go: %d\n", solve(string(s), false))
}
