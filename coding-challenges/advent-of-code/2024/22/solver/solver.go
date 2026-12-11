package solver

import (
	"strconv"
	"strings"
)

func Step(n uint64) uint64 {
	n = (n ^ (n << 6)) & 16777215
	n = (n ^ (n >> 5)) & 16777215
	return (n ^ (n << 11)) & 16777215
}
func Solve(text string, part int) uint64 {
	totals := make([]uint64, 130321)
	var sum uint64
	for _, token := range strings.Fields(text) {
		n, e := strconv.ParseUint(token, 10, 64)
		if e != nil {
			panic(e)
		}
		prev := int(n % 10)
		key := 0
		seen := make([]bool, 130321)
		for i := 0; i < 2000; i++ {
			n = Step(n)
			price := int(n % 10)
			key = (key%6859)*19 + price - prev + 9
			prev = price
			if i >= 3 && !seen[key] {
				seen[key] = true
				totals[key] += uint64(price)
			}
		}
		sum += n
	}
	if part == 1 {
		return sum
	}
	var best uint64
	for _, v := range totals {
		if v > best {
			best = v
		}
	}
	return best
}
