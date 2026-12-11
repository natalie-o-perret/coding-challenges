package main

import (
	"fmt"
	"math/big"
	"math/bits"
	"os"
	"regexp"
	"sort"
	"strconv"
	"strings"
)

func solve(source string) *big.Int {
	type claim struct{ x, y, right, bottom uint64 }
	claims := []claim{}
	ids := map[uint64]bool{}
	pattern := regexp.MustCompile(`^#([0-9]+) @ ([0-9]+),([0-9]+): ([0-9]+)x([0-9]+)$`)
	xs, ys := []uint64{}, []uint64{}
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
		claims = append(claims, claim{v[1], v[2], right, bottom})
		xs = append(xs, v[1], right)
		ys = append(ys, v[2], bottom)
	}
	compress := func(values []uint64) ([]uint64, map[uint64]int) {
		sort.Slice(values, func(i, j int) bool { return values[i] < values[j] })
		unique := []uint64{}
		index := map[uint64]int{}
		for _, value := range values {
			if _, ok := index[value]; !ok {
				index[value] = len(unique)
				unique = append(unique, value)
			}
		}
		return unique, index
	}
	xs, xi := compress(xs)
	ys, yi := compress(ys)
	grid := make([][]int, len(xs))
	for i := range grid {
		grid[i] = make([]int, len(ys))
	}
	for _, c := range claims {
		grid[xi[c.x]][yi[c.y]]++
		grid[xi[c.right]][yi[c.y]]--
		grid[xi[c.x]][yi[c.bottom]]--
		grid[xi[c.right]][yi[c.bottom]]++
	}
	area := new(big.Int)
	for x := range xs {
		for y := range ys {
			if x > 0 {
				grid[x][y] += grid[x-1][y]
			}
			if y > 0 {
				grid[x][y] += grid[x][y-1]
			}
			if x > 0 && y > 0 {
				grid[x][y] -= grid[x-1][y-1]
			}
			if x+1 < len(xs) && y+1 < len(ys) && grid[x][y] > 1 {
				area.Add(area, new(big.Int).Mul(new(big.Int).SetUint64(xs[x+1]-xs[x]), new(big.Int).SetUint64(ys[y+1]-ys[y])))
			}
		}
	}
	return area
}

func main() {
	if solve("#1 @ 1,3: 4x4\n#2 @ 3,1: 4x4\n#3 @ 5,5: 2x2").String() != "4" || solve("#1 @ 0,0: 2x2\n#2 @ 2,0: 2x2").Sign() != 0 || solve("#1 @ 0,0: 1000000000x2\n#2 @ 0,0: 1000000000x2").String() != "2000000000" {
		panic("assertion failed")
	}
	input, err := os.ReadFile("../input.txt")
	if err != nil {
		panic(err)
	}
	fmt.Println("Go:", solve(string(input)))
}
