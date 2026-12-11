package main

import (
	"fmt"
	"math/big"
	"os"
	"sort"
	"strconv"
	"strings"
)

func mobius(number int) int64 {
	sign := int64(1)
	for prime := 2; prime*prime <= number; prime++ {
		if number%prime != 0 {
			continue
		}
		number /= prime
		sign = -sign
		if number%prime == 0 {
			return 0
		}
	}
	if number > 1 {
		return -sign
	}
	return sign
}

func endpoint(text string) int64 {
	if len(text) == 0 || len(text) > 18 || text[0] == '0' {
		panic("expected a positive ID of at most 18 digits, without leading zeroes")
	}
	for _, c := range text {
		if c < '0' || c > '9' {
			panic("invalid ID")
		}
	}
	value, err := strconv.ParseInt(text, 10, 64)
	if err != nil {
		panic(err)
	}
	return value
}

func invalidSum(source string, anyRepeats bool) *big.Int {
	// shortcut: IDs have at most 18 digits, widen the bound and fixed-width peers for larger IDs.
	type interval struct{ low, high int64 }
	ranges := []interval{}
	for _, item := range strings.Split(strings.TrimSpace(source), ",") {
		ends := strings.Split(strings.TrimSpace(item), "-")
		if len(ends) != 2 {
			panic("invalid range")
		}
		low, high := endpoint(ends[0]), endpoint(ends[1])
		if low > high {
			panic("reversed range")
		}
		ranges = append(ranges, interval{low, high})
	}
	sort.Slice(ranges, func(i, j int) bool {
		if ranges[i].low == ranges[j].low {
			return ranges[i].high < ranges[j].high
		}
		return ranges[i].low < ranges[j].low
	})
	merged := []interval{}
	for _, r := range ranges {
		if len(merged) > 0 && r.low <= merged[len(merged)-1].high+1 {
			merged[len(merged)-1].high = max(r.high, merged[len(merged)-1].high)
		} else {
			merged = append(merged, r)
		}
	}
	var powers [19]int64
	powers[0] = 1
	for i := 1; i < len(powers); i++ {
		powers[i] = powers[i-1] * 10
	}
	total := new(big.Int)
	for _, r := range merged {
		for length := 2; length <= 18; length++ {
			for width := 1; width <= length/2; width++ {
				if length%width != 0 || (!anyRepeats && length != 2*width) {
					continue
				}
				// Mobius coefficients deduplicate IDs with several repeating periods.
				coefficient := int64(1)
				if anyRepeats {
					coefficient = -mobius(length / width)
				}
				factor := (powers[length] - 1) / (powers[width] - 1)
				first := max(powers[width-1], (r.low+factor-1)/factor)
				last := min(powers[width]-1, r.high/factor)
				if first <= last {
					term := big.NewInt(coefficient)
					term.Mul(term, big.NewInt(factor))
					term.Mul(term, big.NewInt(first+last))
					term.Mul(term, big.NewInt(last-first+1))
					term.Quo(term, big.NewInt(2))
					total.Add(total, term)
				}
			}
		}
	}
	return total
}

func main() {
	tests := []struct {
		input   string
		repeats bool
		answer  string
	}{
		{"1-120", false, "495"}, {"1-120", true, "606"}, {"11-22,22-33", true, "66"},
		{"121212-121212", false, "0"}, {"121212-121212", true, "121212"}, {"111111-111111", true, "111111"},
		{"10000-10005", true, "0"}, {"999999999999999999-999999999999999999", true, "999999999999999999"},
	}
	for _, test := range tests {
		if invalidSum(test.input, test.repeats).String() != test.answer {
			panic("invalid-ID assertion failed")
		}
	}
	input, err := os.ReadFile("../input.txt")
	if err != nil {
		panic(err)
	}
	fmt.Printf("Go: %s\n", invalidSum(string(input), false))
}
