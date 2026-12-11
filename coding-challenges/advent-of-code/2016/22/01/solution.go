package main

import (
	"fmt"
	"os"
	"regexp"
	"sort"
	"strconv"
	"strings"
)

type node struct {
	x, y       int
	size, used int64
}

var nodePattern = regexp.MustCompile(`^/dev/grid/node-x([0-9]+)-y([0-9]+)\s+([0-9]+)T\s+([0-9]+)T\s+([0-9]+)T\s+([0-9]+)%$`)

func solve(source string, transfer bool) int {
	nodes := []node{}
	coords := map[[2]int]bool{}
	for _, line := range strings.Split(source, "\n") {
		line = strings.TrimSpace(line)
		if line == "" || strings.HasPrefix(line, "root@") || strings.HasPrefix(line, "Filesystem") {
			continue
		}
		m := nodePattern.FindStringSubmatch(line)
		if m == nil {
			panic("Invalid node")
		}
		v := [6]int64{}
		for i := range v {
			n, e := strconv.ParseInt(m[i+1], 10, 63)
			if e != nil {
				panic(e)
			}
			v[i] = n
		}
		p := [2]int{int(v[0]), int(v[1])}
		if coords[p] || v[2] <= 0 || v[3] > v[2] || v[4] != v[2]-v[3] || v[5] > 100 {
			panic("Invalid capacity or duplicate node")
		}
		coords[p] = true
		nodes = append(nodes, node{p[0], p[1], v[2], v[3]})
	}
	n := len(nodes)
	target, goal := -1, -1
	initial := make([]int64, n)
	floor := int64(1<<63 - 1)
	for i, v := range nodes {
		initial[i] = v.used
		if v.size < floor {
			floor = v.size
		}
		if v.x == 0 && v.y == 0 {
			target = i
		}
		if v.y == 0 && (goal < 0 || v.x > nodes[goal].x) {
			goal = i
		}
	}
	if target < 0 {
		panic("Missing origin")
	}
	if !transfer {
		count := 0
		for a, u := range initial {
			for b, v := range nodes {
				if a != b && u > 0 && u <= v.size-v.used {
					count++
				}
			}
		}
		return count
	}
	if initial[goal] == 0 {
		panic("Empty goal node")
	}
	adj := make([][]int, n)
	for a, v := range nodes {
		for b, w := range nodes {
			dx, dy := v.x-w.x, v.y-w.y
			if dx < 0 {
				dx = -dx
			}
			if dy < 0 {
				dy = -dy
			}
			if dx+dy == 1 {
				adj[a] = append(adj[a], b)
			}
		}
	}
	open := make([]bool, n)
	positive := []int64{}
	empty := []int{}
	maxSize := int64(0)
	for i, v := range nodes {
		open[i] = v.used <= floor
		if v.used == 0 {
			empty = append(empty, i)
		}
		if open[i] {
			if v.size > maxSize {
				maxSize = v.size
			}
			if v.used > 0 {
				positive = append(positive, v.used)
			}
		}
	}
	sort.Slice(positive, func(i, j int) bool { return positive[i] < positive[j] })
	fast := len(empty) == 1 && open[goal] && open[target] && len(positive) > 0
	if fast && len(positive) > 1 && positive[0] <= maxSize-positive[1] {
		fast = false
	}
	if fast {
		for w, v := range nodes {
			if !open[w] {
				if v.used <= maxSize || v.size-v.used >= positive[0] {
					fast = false
				}
				for _, b := range adj[w] {
					if !open[b] && v.used <= nodes[b].size-nodes[b].used {
						fast = false
					}
				}
			}
		}
	}
	if fast {
		type state struct{ hole, goal, d int }
		q := []state{{empty[0], goal, 0}}
		seen := map[[2]int]bool{{empty[0], goal}: true}
		for h := 0; h < len(q); h++ {
			s := q[h]
			if s.goal == target {
				return s.d
			}
			for _, a := range adj[s.hole] {
				if !open[a] {
					continue
				}
				g := s.goal
				if a == g {
					g = s.hole
				}
				key := [2]int{a, g}
				if !seen[key] {
					seen[key] = true
					q = append(q, state{a, g, s.d + 1})
				}
			}
		}
	} else {
		type state struct {
			used    []int64
			goal, d int
		}
		key := func(u []int64, g int) string { return fmt.Sprint(g, ":", u) }
		q := []state{{initial, goal, 0}}
		seen := map[string]bool{key(initial, goal): true}
		for h := 0; h < len(q); h++ {
			s := q[h]
			if s.goal == target {
				return s.d
			}
			for a, u := range s.used {
				if u == 0 {
					continue
				}
				for _, b := range adj[a] {
					if u > nodes[b].size-s.used[b] {
						continue
					}
					next := append([]int64(nil), s.used...)
					next[b] += u
					next[a] = 0
					g := s.goal
					if a == g {
						g = b
					}
					k := key(next, g)
					if !seen[k] {
						seen[k] = true
						q = append(q, state{next, g, s.d + 1})
					}
				}
			}
		}
	}
	panic("Goal data cannot reach origin")
}
func main() {
	sample := "/dev/grid/node-x0-y0 10T 0T 10T 0%\n/dev/grid/node-x1-y0 10T 6T 4T 60%"
	if solve(sample, false) != 1 || solve(sample, true) != 1 || solve("/dev/grid/node-x0-y0 10T 3T 7T 30%\n/dev/grid/node-x1-y0 10T 6T 4T 60%", true) != 1 {
		panic("Assertion failed")
	}
	input, e := os.ReadFile("../input.txt")
	if e != nil {
		panic(e)
	}
	fmt.Printf("Go: %d\n", solve(string(input), false))
}
