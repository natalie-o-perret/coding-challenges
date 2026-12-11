package aoc2021

import (
	"math"
	"regexp"
)

func floorDiv(a, b int) int {
	q := a / b
	if a%b < 0 {
		q--
	}
	return q
}
func ceilDiv(a, b int) int {
	q := a / b
	if a%b > 0 {
		q++
	}
	return q
}

func Day17(source string, part int) string {
	fields := regexp.MustCompile(`^\s*target area: x=(-?\d+)\.\.(-?\d+),\s*y=(-?\d+)\.\.(-?\d+)\s*$`).FindStringSubmatch(source)
	require(fields != nil, "invalid target")
	xlo, xhi, ylo, yhi := number(fields[1]), number(fields[2]), number(fields[3]), number(fields[4])
	require(xlo <= xhi && ylo <= yhi, "reversed target")
	hits := map[int][]int{}
	tails := map[int]int{}
	last := 0
	for initial := min(xlo, 0); initial <= max(xhi, 0); initial++ {
		x, velocity, time := 0, initial, 0
		for {
			time++
			x = plus(x, velocity)
			velocity -= sign(velocity)
			if xlo <= x && x <= xhi {
				hits[time] = append(hits[time], initial)
				last = max(last, time)
				if velocity == 0 {
					tails[initial] = time
				}
			}
			if velocity == 0 || velocity > 0 && x > xhi || velocity < 0 && x < xlo {
				break
			}
		}
		require(initial != math.MaxInt, "target bound too large to enumerate")
	}
	require(!(len(tails) > 0 && ylo <= 0 && yhi >= 0), "infinitely many hitting velocities and unbounded height")
	limit := last
	if len(tails) > 0 {
		limit = times(2, max(abs(ylo), abs(yhi)))
	}
	pairs := map[point]bool{}
	height := 0
	for time := 1; time <= limit; time++ {
		horizontal := append([]int(nil), hits[time]...)
		for velocity, start := range tails {
			if start <= time {
				horizontal = append(horizontal, velocity)
			}
		}
		a, b := time, time-1
		if a%2 == 0 {
			a /= 2
		} else {
			b /= 2
		}
		offset := times(a, b)
		low, high := ceilDiv(plus(ylo, offset), time), floorDiv(plus(yhi, offset), time)
		for _, vx := range horizontal {
			for vy := low; vy <= high; vy++ {
				pairs[point{vx, vy}] = true
				if vy > 0 {
					a, b := vy, plus(vy, 1)
					if a%2 == 0 {
						a /= 2
					} else {
						b /= 2
					}
					height = max(height, times(a, b))
				}
				require(vy != math.MaxInt, "velocity bound too large to enumerate")
			}
		}
	}
	require(len(pairs) > 0, "no hitting velocity")
	if part == 1 {
		return answer(height)
	}
	return answer(len(pairs))
}
