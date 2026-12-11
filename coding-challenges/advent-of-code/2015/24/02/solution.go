package main

import (
	"fmt"
	"math/big"
	"os"
	"slices"
	"strconv"
	"strings"
)

type search struct {
	weights []uint64
	used    []bool
	target  uint64
	memo    map[string]bool
}

func (s *search) partition(left int) bool {
	if left == 1 {
		return true
	}
	state := make([]byte, len(s.used))
	first := -1
	for i, taken := range s.used {
		if taken {
			state[i] = 1
		} else if first < 0 {
			first = i
		}
	}
	key := string(state)
	if result, found := s.memo[key]; found {
		return result
	}
	s.used[first] = true
	possible := s.weights[first] <= s.target && s.fill(first+1, s.target-s.weights[first], left)
	s.used[first] = false
	s.memo[key] = possible
	return possible
}

func (s *search) fill(start int, need uint64, left int) bool {
	if need == 0 {
		return s.partition(left - 1)
	}
	var available uint64
	for i := start; i < len(s.weights); i++ {
		if !s.used[i] {
			available += s.weights[i]
		}
	}
	if available < need {
		return false
	}
	var previous uint64
	for i := start; i < len(s.weights); i++ {
		w := s.weights[i]
		if s.used[i] || w > need || w == previous {
			continue
		}
		previous = w
		s.used[i] = true
		possible := s.fill(i+1, need-w, left)
		s.used[i] = false
		if possible {
			return true
		}
	}
	return false
}

func (s *search) choose(start, count int, need uint64, product *big.Int, groups int, best **big.Int) {
	if count == 0 {
		if need == 0 && s.partition(groups-1) && (*best == nil || product.Cmp(*best) < 0) {
			*best = new(big.Int).Set(product)
		}
		return
	}
	if len(s.weights)-start < count || *best != nil && product.Cmp(*best) >= 0 {
		return
	}
	var largest, smallest uint64
	for i := 0; i < count; i++ {
		largest += s.weights[start+i]
		smallest += s.weights[len(s.weights)-1-i]
	}
	if largest < need || smallest > need {
		return
	}
	var previous uint64
	for i := start; i <= len(s.weights)-count; i++ {
		w := s.weights[i]
		if w > need || w == previous {
			continue
		}
		previous = w
		s.used[i] = true
		s.choose(i+1, count-1, need-w, new(big.Int).Mul(product, new(big.Int).SetUint64(w)), groups, best)
		s.used[i] = false
	}
}

func solve(input []uint64, groups int) (*big.Int, error) {
	if len(input) == 0 {
		return nil, fmt.Errorf("package weights must be positive")
	}
	var total uint64
	for _, w := range input {
		if w == 0 {
			return nil, fmt.Errorf("package weights must be positive")
		}
		if ^uint64(0)-total < w {
			return nil, fmt.Errorf("total weight exceeds uint64")
		}
		total += w
	}
	if total%uint64(groups) != 0 {
		return nil, fmt.Errorf("total weight must be divisible by the group count")
	}
	weights := slices.Clone(input)
	slices.Sort(weights)
	slices.Reverse(weights)
	s := search{weights, make([]bool, len(weights)), total / uint64(groups), make(map[string]bool)}
	for size := 1; size <= len(weights); size++ {
		var best *big.Int
		s.choose(0, size, s.target, big.NewInt(1), groups, &best)
		if best != nil {
			return best, nil
		}
	}
	return nil, fmt.Errorf("packages cannot be partitioned into equal-weight groups")
}

func main() {
	check := func(weights []uint64, groups int, want string) {
		got, err := solve(weights, groups)
		if err != nil || got.String() != want {
			panic(fmt.Sprintf("assertion failed: %v, %v, want %s", got, err, want))
		}
	}
	sample := []uint64{1, 2, 3, 4, 5, 7, 8, 9, 10, 11}
	check(sample, 3, "99")
	check(sample, 4, "44")
	check([]uint64{1, 2, 3, 4, 5, 9, 10, 12, 14}, 3, "90")
	check([]uint64{1, 1, 1, 1, 2, 2, 2, 2}, 3, "4")
	check([]uint64{1, 1, 1, 1, 2, 2, 2, 2}, 4, "2")
	ones := make([]uint64, 36)
	for i := range ones {
		ones[i] = 1
	}
	check(ones, 3, "1")
	check([]uint64{1000000000000, 1000000000000, 1000000000000, 1000000000000, 1000000000000, 1000000000000}, 3, "1000000000000000000000000")
	for _, invalid := range [][]uint64{nil, {0, 1, 2}, {1, 2, 4}, {1, 2, 3, 6}, {^uint64(0), 1}} {
		if _, err := solve(invalid, 3); err == nil {
			panic("expected invalid or impossible partition to fail")
		}
	}
	data, err := os.ReadFile("../input.txt")
	if err != nil {
		panic(err)
	}
	var weights []uint64
	for _, word := range strings.Fields(string(data)) {
		w, err := strconv.ParseUint(word, 10, 64)
		if err != nil {
			panic("package weights must be positive integers")
		}
		weights = append(weights, w)
	}
	answer, err := solve(weights, 4)
	if err != nil {
		panic(err)
	}
	fmt.Printf("Go: %s\n", answer)
}
