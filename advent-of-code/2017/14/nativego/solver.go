package day14

import (
	common "github.com/natalie-o-perret/coding-challenges/advent-of-code/2017/common"
	"strconv"
	"strings"
)

func RegionCount(cells []int) int64 {
	remaining := map[int]bool{}
	for _, n := range cells {
		remaining[n] = true
	}
	groups := int64(0)
	for len(remaining) > 0 {
		first := 0
		for n := range remaining {
			first = n
			break
		}
		delete(remaining, first)
		pending := []int{first}
		groups++
		for len(pending) > 0 {
			n := pending[len(pending)-1]
			pending = pending[:len(pending)-1]
			neighbours := []int{n - 128, n + 128}
			if n%128 > 0 {
				neighbours = append(neighbours, n-1)
			}
			if n%128 < 127 {
				neighbours = append(neighbours, n+1)
			}
			for _, other := range neighbours {
				if remaining[other] {
					delete(remaining, other)
					pending = append(pending, other)
				}
			}
		}
	}
	return groups
}
func Solve(source string, part int) int64 {
	key := strings.TrimRight(source, "\r\n")
	if key == "" || strings.ContainsAny(key, "\r\n") {
		panic("invalid key")
	}
	cells := []int{}
	for y := 0; y < 128; y++ {
		for i, b := range common.KnotHash(key + "-" + strconv.Itoa(y)) {
			for bit := 0; bit < 8; bit++ {
				if b&(128>>bit) != 0 {
					cells = append(cells, y*128+i*8+bit)
				}
			}
		}
	}
	if part == 1 {
		return int64(len(cells))
	}
	return RegionCount(cells)
}
