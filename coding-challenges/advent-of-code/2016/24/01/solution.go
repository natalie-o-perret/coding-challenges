package main

import (
	"fmt"
	"os"
	"sort"
	"strings"
)

type point struct{ x, y int }

func shortestRoute(text string, returnHome bool) int {
	grid := strings.Split(strings.TrimRight(text, "\r\n"), "\n")
	for i := range grid {
		grid[i] = strings.TrimSuffix(grid[i], "\r")
	}
	if len(grid[0]) == 0 {
		panic("empty maze")
	}
	points := map[byte]point{}
	for y, row := range grid {
		if len(row) != len(grid[0]) {
			panic("expected rectangular maze")
		}
		for x := 0; x < len(row); x++ {
			cell := row[x]
			if cell >= '0' && cell <= '9' {
				if _, ok := points[cell]; ok {
					panic("duplicate numbered location")
				}
				points[cell] = point{x, y}
			} else if cell != '#' && cell != '.' {
				panic("invalid maze cell")
			}
		}
	}
	if _, ok := points['0']; !ok {
		panic("missing start")
	}
	labels := make([]int, 0, len(points))
	for label := range points {
		labels = append(labels, int(label))
	}
	sort.Ints(labels)
	locations := make([]point, len(labels))
	for i, label := range labels {
		locations[i] = points[byte(label)]
	}
	n := len(locations)
	distances := make([][]int, n)
	for start, p := range locations {
		visited := map[point]int{p: 0}
		queue := []point{p}
		for head := 0; head < len(queue); head++ {
			p := queue[head]
			for _, next := range []point{{p.x - 1, p.y}, {p.x + 1, p.y}, {p.x, p.y - 1}, {p.x, p.y + 1}} {
				if next.x < 0 || next.y < 0 || next.y >= len(grid) || next.x >= len(grid[0]) || grid[next.y][next.x] == '#' {
					continue
				}
				if _, ok := visited[next]; !ok {
					visited[next] = visited[p] + 1
					queue = append(queue, next)
				}
			}
		}
		distances[start] = make([]int, n)
		for target, q := range locations {
			d, ok := visited[q]
			if !ok {
				panic("unreachable numbered location")
			}
			distances[start][target] = d
		}
	}
	full := 1 << n
	infinity := int(^uint(0) >> 1)
	dp := make([][]int, full)
	for mask := range dp {
		dp[mask] = make([]int, n)
		for last := range dp[mask] {
			dp[mask][last] = infinity
		}
	}
	dp[1][0] = 0
	for mask := 1; mask < full; mask++ {
		for last := 0; last < n; last++ {
			if dp[mask][last] == infinity {
				continue
			}
			for target := 0; target < n; target++ {
				if mask&(1<<target) == 0 {
					next := mask | (1 << target)
					value := dp[mask][last] + distances[last][target]
					if value < dp[next][target] {
						dp[next][target] = value
					}
				}
			}
		}
	}
	best := infinity
	for last := 0; last < n; last++ {
		if dp[full-1][last] == infinity {
			continue
		}
		value := dp[full-1][last]
		if returnHome {
			value += distances[last][0]
		}
		if value < best {
			best = value
		}
	}
	return best
}

func main() {
	sample := "###########\n#0.1.....2#\n#.#######.#\n#4.......3#\n###########"
	if shortestRoute(sample, false) != 14 || shortestRoute(sample, true) != 20 || shortestRoute("0.2", false) != 2 || shortestRoute("0", true) != 0 {
		panic("assertion failed")
	}
	input, err := os.ReadFile("../input.txt")
	if err != nil {
		panic(err)
	}
	fmt.Printf("Go: %d\n", shortestRoute(string(input), false))
}
