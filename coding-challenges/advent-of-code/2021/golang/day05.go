package aoc2021

import "regexp"

func Day05(source string, part int) string {
	pattern := regexp.MustCompile(`^(-?\d+),(-?\d+)\s*->\s*(-?\d+),(-?\d+)$`)
	counts := map[point]int{}
	for _, line := range lines(source) {
		fields := pattern.FindStringSubmatch(line)
		require(fields != nil, "invalid vent")
		x, y, endX, endY := number(fields[1]), number(fields[2]), number(fields[3]), number(fields[4])
		dx, dy := minus(endX, x), minus(endY, y)
		if dx != 0 && dy != 0 {
			if part == 1 {
				continue
			}
			require(abs(dx) == abs(dy), "diagonal must be 45 degrees")
		}
		length := max(abs(dx), abs(dy))
		for step := 0; step <= length; step++ {
			counts[point{plus(x, times(sign(dx), step)), plus(y, times(sign(dy), step))}]++
		}
	}
	total := 0
	for _, count := range counts {
		if count >= 2 {
			total++
		}
	}
	return answer(total)
}
