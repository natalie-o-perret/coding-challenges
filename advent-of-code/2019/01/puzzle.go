package puzzle

import (
	"strconv"
	"strings"
)

func Solve(text string, part int) int64 {
	var total int64
	for _, token := range strings.Fields(text) {
		mass, err := strconv.ParseInt(token, 10, 64)
		if err != nil || mass < 0 {
			panic("invalid mass")
		}
		fuel := mass/3 - 2
		if part == 2 {
			fuel = max(int64(0), fuel)
		}
		total += fuel
		for part == 2 && fuel > 0 {
			fuel = max(int64(0), fuel/3-2)
			total += fuel
		}
	}
	return total
}
func Check() bool {
	return Solve("12 14 1969 100756", 1) == 34241 && Solve("12 14 1969 100756", 2) == 51316 && Solve("0 2", 2) == 0 && Solve("2", 1) == -2
}
