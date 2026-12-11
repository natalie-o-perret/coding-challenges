package day11

import "strings"

func abs(x int64) int64 {
	if x < 0 {
		return -x
	}
	return x
}
func Solve(source string, part int) int64 {
	x, y, peak := int64(0), int64(0), int64(0)
	steps := map[string][2]int64{"n": {0, 1}, "ne": {1, 0}, "se": {1, -1}, "s": {0, -1}, "sw": {-1, 0}, "nw": {-1, 1}}
	for _, step := range strings.Split(strings.TrimSpace(source), ",") {
		delta, ok := steps[step]
		if !ok {
			panic("invalid direction")
		}
		x += delta[0]
		y += delta[1]
		peak = max(peak, abs(x), abs(y), abs(x+y))
	}
	if part == 1 {
		return max(abs(x), abs(y), abs(x+y))
	}
	return peak
}
