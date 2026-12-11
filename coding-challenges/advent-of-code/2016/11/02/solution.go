package main

import (
	"fmt"
	"os"
	"path/filepath"
	"regexp"
	"sort"
	"strings"
)

func safe(ps []byte) bool {
	generators := 0
	for _, p := range ps {
		generators |= 1 << (p / 4)
	}
	for _, p := range ps {
		if p/4 != p%4 && generators&(1<<(p%4)) != 0 {
			return false
		}
	}
	return true
}
func solve(text string, extra bool) int {
	lines := strings.Split(strings.TrimSpace(text), "\n")
	if len(lines) != 4 {
		panic("Expected four floors")
	}
	elements := map[string][2]int{}
	pattern := regexp.MustCompile(`([a-z]+)(?:-compatible)? (generator|microchip)`)
	for floor, line := range lines {
		if !strings.HasPrefix(line, "The "+[]string{"first", "second", "third", "fourth"}[floor]+" floor contains ") {
			panic("Invalid floor")
		}
		for _, m := range pattern.FindAllStringSubmatch(line, -1) {
			p, ok := elements[m[1]]
			if !ok {
				p = [2]int{-1, -1}
			}
			k := 0
			if m[2] == "microchip" {
				k = 1
			}
			if p[k] != -1 {
				panic("Duplicate item")
			}
			p[k] = floor
			elements[m[1]] = p
		}
	}
	pairs := []byte{}
	for _, p := range elements {
		if p[0] < 0 || p[1] < 0 {
			panic("Incomplete pair")
		}
		pairs = append(pairs, byte(4*p[0]+p[1]))
	}
	if len(pairs) == 0 {
		panic("No items")
	}
	if extra {
		pairs = append(pairs, 0, 0)
	}
	if !safe(pairs) {
		panic("Unsafe initial state")
	}
	sort.Slice(pairs, func(i, j int) bool { return pairs[i] < pairs[j] })
	type state struct {
		e  int
		ps []byte
		d  int
	}
	key := func(e int, ps []byte) string { return string(append([]byte{byte(e)}, ps...)) }
	seen := map[string]bool{key(0, pairs): true}
	queue := []state{{0, pairs, 0}}
	for head := 0; head < len(queue); head++ {
		s := queue[head]
		done := true
		items := []int{}
		below := false
		for i, p := range s.ps {
			if p != 15 {
				done = false
			}
			if int(p/4) == s.e {
				items = append(items, 2*i)
			}
			if int(p%4) == s.e {
				items = append(items, 2*i+1)
			}
			if int(p/4) < s.e || int(p%4) < s.e {
				below = true
			}
		}
		if done {
			return s.d
		}
		for _, dest := range []int{s.e - 1, s.e + 1} {
			if dest < 0 || dest > 3 || (dest < s.e && !below) {
				continue
			}
			for a := range items {
				for b := a; b < len(items); b++ {
					moved := append([]byte{}, s.ps...)
					move := func(item int) {
						delta := dest - s.e
						if item%2 == 0 {
							delta *= 4
						}
						moved[item/2] = byte(int(moved[item/2]) + delta)
					}
					move(items[a])
					if a != b {
						move(items[b])
					}
					if safe(moved) {
						sort.Slice(moved, func(i, j int) bool { return moved[i] < moved[j] })
						k := key(dest, moved)
						if !seen[k] {
							seen[k] = true
							queue = append(queue, state{dest, moved, s.d + 1})
						}
					}
				}
			}
		}
	}
	panic("No solution")
}
func main() {
	sample := "The first floor contains a hydrogen-compatible microchip and a lithium-compatible microchip.\nThe second floor contains a hydrogen generator.\nThe third floor contains a lithium generator.\nThe fourth floor contains nothing relevant."
	if solve(sample, false) != 11 {
		panic("Assertion failed")
	}
	text, e := os.ReadFile("../input.txt")
	if e != nil {
		panic(e)
	}
	cwd, e := os.Getwd()
	if e != nil {
		panic(e)
	}
	fmt.Println("Go:", solve(string(text), filepath.Base(cwd) == "02"))
}
