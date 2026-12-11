package main

import (
	"fmt"
	"math/big"
	"os"
	"strconv"
	"strings"
)

func number(s string) int64 {
	n, e := strconv.ParseInt(strings.TrimSpace(s), 10, 64)
	if e != nil {
		panic(e)
	}
	return n
}
func addChecked(a, b int64) int64 {
	n := new(big.Int).Add(big.NewInt(a), big.NewInt(b))
	if !n.IsInt64() {
		panic("answer overflow")
	}
	return n.Int64()
}
func solve(source string, part2 bool) int64 {
	sections := strings.Split(strings.TrimSpace(strings.ReplaceAll(source, "\r", "")), "\n\n")
	if len(sections) != 2 {
		panic("expected rules and updates")
	}
	edges := [][2]int64{}
	for _, l := range strings.Split(sections[0], "\n") {
		f := strings.Split(l, "|")
		if len(f) != 2 {
			panic("invalid rule")
		}
		edges = append(edges, [2]int64{number(f[0]), number(f[1])})
	}
	total := int64(0)
	for _, l := range strings.Split(sections[1], "\n") {
		row := []int64{}
		pos := map[int64]int{}
		for i, n := range strings.Split(l, ",") {
			v := number(n)
			if _, ok := pos[v]; ok {
				panic("duplicate page")
			}
			pos[v] = i
			row = append(row, v)
		}
		if len(row)%2 != 1 {
			panic("expected odd update")
		}
		valid := true
		for _, e := range edges {
			a, oka := pos[e[0]]
			b, okb := pos[e[1]]
			if oka && okb && a >= b {
				valid = false
			}
		}
		if valid && !part2 {
			total = addChecked(total, row[len(row)/2])
		}
		if !valid && part2 {
			pending := append([]int64{}, row...)
			ordered := []int64{}
			for len(pending) > 0 {
				index := -1
				for i, v := range pending {
					ready := true
					for _, e := range edges {
						if e[1] == v {
							for _, a := range pending {
								if a == e[0] {
									ready = false
								}
							}
						}
					}
					if ready {
						index = i
						break
					}
				}
				if index < 0 {
					panic("cyclic induced rules")
				}
				ordered = append(ordered, pending[index])
				pending = append(pending[:index], pending[index+1:]...)
			}
			total = addChecked(total, ordered[len(row)/2])
		}
	}
	return total
}

func main() {
	if solve("1|2\n2|3\n\n1,2,3\n3,1,2\n2,3,1\n", false) != 2 || solve("1|2\n2|3\n\n1,2,3\n3,1,2\n2,3,1\n", true) != 4 {
		panic("example assertion failed")
	}
	s, e := os.ReadFile("../input.txt")
	if e != nil {
		panic(e)
	}
	fmt.Printf("Go: %d\n", solve(string(s), false))
}
