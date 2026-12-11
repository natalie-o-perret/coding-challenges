package main

import (
	"fmt"
	"math/bits"
	"os"
	"regexp"
	"strconv"
	"strings"
)

func solve(source string) uint64 {
	type claim struct{ id, x, y, right, bottom uint64 }
	claims := []claim{}
	ids := map[uint64]bool{}
	pattern := regexp.MustCompile(`^#([0-9]+) @ ([0-9]+),([0-9]+): ([0-9]+)x([0-9]+)$`)
	for _, line := range strings.Split(source, "\n") {
		line = strings.TrimSpace(line)
		if line == "" {
			continue
		}
		match := pattern.FindStringSubmatch(line)
		if match == nil {
			panic("invalid claim")
		}
		var v [5]uint64
		for i := range v {
			value, err := strconv.ParseUint(match[i+1], 10, 64)
			if err != nil {
				panic(err)
			}
			v[i] = value
		}
		if v[3] == 0 || v[4] == 0 || ids[v[0]] {
			panic("empty or duplicate claim")
		}
		ids[v[0]] = true
		right, carry := bits.Add64(v[1], v[3], 0)
		if carry != 0 {
			panic("coordinate overflow")
		}
		bottom, carry := bits.Add64(v[2], v[4], 0)
		if carry != 0 {
			panic("coordinate overflow")
		}
		claims = append(claims, claim{v[0], v[1], v[2], right, bottom})
	}
	overlapping := map[uint64]bool{}
	for i, a := range claims {
		for _, b := range claims[:i] {
			if a.x < b.right && b.x < a.right && a.y < b.bottom && b.y < a.bottom {
				overlapping[a.id] = true
				overlapping[b.id] = true
			}
		}
	}
	intact := []uint64{}
	for _, c := range claims {
		if !overlapping[c.id] {
			intact = append(intact, c.id)
		}
	}
	if len(intact) != 1 {
		panic("expected exactly one intact claim")
	}
	return intact[0]
}

func main() {
	if solve("#1 @ 1,3: 4x4\n#2 @ 3,1: 4x4\n#3 @ 5,5: 2x2") != 3 || solve("#42 @ 999999999,0: 2x2") != 42 {
		panic("assertion failed")
	}
	input, err := os.ReadFile("../input.txt")
	if err != nil {
		panic(err)
	}
	fmt.Println("Go:", solve(string(input)))
}
