package main

import (
	"fmt"
	"os"
	"sort"
	"strconv"
	"strings"
)

func solve(source string, maximum uint64) (uint64, uint64, bool) {
	ranges := [][2]uint64{{maximum + 1, maximum + 1}}
	for _, line := range strings.Split(source, "\n") {
		line = strings.TrimSpace(line)
		if line == "" {
			continue
		}
		t := strings.Split(line, "-")
		if len(t) != 2 {
			panic("Invalid range")
		}
		a, e := strconv.ParseUint(t[0], 10, 64)
		if e != nil {
			panic(e)
		}
		b, e := strconv.ParseUint(t[1], 10, 64)
		if e != nil {
			panic(e)
		}
		if a > b || b > maximum {
			panic("Invalid bounds")
		}
		ranges = append(ranges, [2]uint64{a, b})
	}
	sort.Slice(ranges, func(i, j int) bool { return ranges[i][0] < ranges[j][0] })
	var cursor, count, first uint64
	found := false
	for _, r := range ranges {
		if r[0] > cursor {
			if !found {
				first = cursor
				found = true
			}
			count += r[0] - cursor
		}
		if r[1]+1 > cursor {
			cursor = r[1] + 1
		}
	}
	return first, count, found
}
func main() {
	a, b, ok := solve("5-8\n0-2\n4-7", 9)
	if a != 3 || b != 2 || !ok {
		panic("sample")
	}
	_, b, ok = solve("0-4294967295", 4294967295)
	if b != 0 || ok {
		panic("inclusive bound")
	}
	input, e := os.ReadFile("../input.txt")
	if e != nil {
		panic(e)
	}
	a, _, ok = solve(string(input), 4294967295)
	if !ok {
		panic("No allowed address")
	}
	fmt.Printf("Go: %d\n", a)
}
