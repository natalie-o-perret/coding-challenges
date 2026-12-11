package main

import (
	"fmt"
	"os"
	"strconv"
	"strings"
)

func solve(source string) int {
	points := [][4]int64{}
	for _, line := range strings.Split(strings.TrimSpace(source), "\n") {
		if strings.TrimSpace(line) == "" {
			continue
		}
		fields := strings.Split(strings.TrimSpace(line), ",")
		if len(fields) != 4 {
			panic("Expected four coordinates")
		}
		var p [4]int64
		for i, field := range fields {
			v, err := strconv.ParseInt(strings.TrimSpace(field), 10, 64)
			if err != nil {
				panic(err)
			}
			p[i] = v
		}
		points = append(points, p)
	}
	parent := make([]int, len(points))
	for i := range parent {
		parent[i] = i
	}
	var root func(int) int
	root = func(i int) int {
		for parent[i] != i {
			parent[i] = parent[parent[i]]
			i = parent[i]
		}
		return i
	}
	for i, p := range points {
		for j := 0; j < i; j++ {
			var distance uint64
			for k, v := range p {
				other := points[j][k]
				var d uint64
				if v >= other {
					d = uint64(v) - uint64(other)
				} else {
					d = uint64(other) - uint64(v)
				}
				if d > 3 {
					distance = 4
					break
				}
				distance += d
				if distance > 3 {
					break
				}
			}
			if distance <= 3 {
				parent[root(i)] = root(j)
			}
		}
	}
	count := 0
	for i := range parent {
		if root(i) == i {
			count++
		}
	}
	return count
}
func main() {
	if solve("0,0,0,0\n0,0,0,0\n3,0,0,0\n6,0,0,0\n10,0,0,0") != 2 || solve("") != 0 || solve("-9223372036854775808,0,0,0\n9223372036854775807,0,0,0") != 2 {
		panic("Constellation test")
	}
	input, err := os.ReadFile("../input.txt")
	if err != nil {
		panic(err)
	}
	fmt.Printf("Go: %d\n", solve(string(input)))
}
