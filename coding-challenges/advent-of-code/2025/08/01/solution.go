package main

import (
	"fmt"
	"os"
	"sort"
	"strconv"
	"strings"
)

type edge struct {
	distance uint64
	i, j     int
}

func solve(source string, count int) int64 {
	points := [][3]int64{}
	for _, line := range strings.Split(strings.TrimRight(strings.ReplaceAll(source, "\r\n", "\n"), "\n"), "\n") {
		parts := strings.Split(line, ",")
		if len(parts) != 3 {
			panic("expected three coordinates")
		}
		var point [3]int64
		for k, s := range parts {
			digits := strings.TrimPrefix(s, "-")
			if digits == "" {
				panic("invalid coordinate")
			}
			for _, c := range digits {
				if c < '0' || c > '9' {
					panic("invalid coordinate")
				}
			}
			x, err := strconv.ParseInt(s, 10, 64)
			if err != nil || x < -1000000000 || x > 1000000000 {
				panic("coordinate exceeds 10^9")
			}
			point[k] = x
		}
		points = append(points, point)
	}
	// shortcut: quadratic edge storage, replace all-pairs sorting above 3000 boxes
	n := len(points)
	if n < 2 || n > 3000 {
		panic("expected 2..3000 boxes")
	}
	edges := []edge{}
	for i := 0; i < n; i++ {
		for j := i + 1; j < n; j++ {
			var distance uint64
			for k := 0; k < 3; k++ {
				d := points[i][k] - points[j][k]
				distance += uint64(d * d)
			}
			edges = append(edges, edge{distance, i, j})
		}
	}
	sort.Slice(edges, func(i, j int) bool {
		a, b := edges[i], edges[j]
		if a.distance != b.distance {
			return a.distance < b.distance
		}
		if a.i != b.i {
			return a.i < b.i
		}
		return a.j < b.j
	})
	if count < 0 || count > len(edges) {
		panic("not enough pairs")
	}
	parent, sizes := make([]int, n), make([]int, n)
	for i := range parent {
		parent[i] = i
		sizes[i] = 1
	}
	root := func(i int) int {
		for parent[i] != i {
			parent[i] = parent[parent[i]]
			i = parent[i]
		}
		return i
	}
	for _, e := range edges[:count] {
		a, b := root(e.i), root(e.j)
		if a != b {
			if sizes[a] < sizes[b] {
				a, b = b, a
			}
			parent[b] = a
			sizes[a] += sizes[b]
		}
	}
	circuits := []int{}
	for i := range parent {
		if parent[i] == i {
			circuits = append(circuits, sizes[i])
		}
	}
	sort.Sort(sort.Reverse(sort.IntSlice(circuits)))
	result := int64(1)
	for _, size := range circuits[:min(3, len(circuits))] {
		result *= int64(size)
	}
	return result
}

func main() {
	if solve("1,0,0\n4,100,100\n8,0,0\n12,100,100\n", 2) != 4 || solve("-999999998,0,0\n1,0,0\n1000000000,0,0\n1,1,0\n", 3) != 4 {
		panic("assertion failed")
	}
	if solve("1,0,0\n2,0,0\n4,0,0\n8,0,0\n", 3) != 3 || solve("1,0,0\n3,0,0\n5,0,0\n7,0,0\n", 2) != 3 {
		panic("assertion failed")
	}
	source, err := os.ReadFile("../input.txt")
	if err != nil {
		panic(err)
	}
	fmt.Printf("Go: %d\n", solve(string(source), 1000))
}
