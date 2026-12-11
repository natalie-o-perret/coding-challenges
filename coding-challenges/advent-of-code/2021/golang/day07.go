package aoc2021

import "slices"

func Day07(source string, part int) string {
	values := csv(source)
	slices.Sort(values)
	if part == 1 {
		total, median := 0, values[len(values)/2]
		for _, value := range values {
			total = plus(total, abs(minus(value, median)))
		}
		return answer(total)
	}
	total := 0
	for _, value := range values {
		total = plus(total, value)
	}
	mean := total / len(values)
	if total < 0 && total%len(values) != 0 {
		mean--
	}
	cost := func(target int) int {
		sum := 0
		for _, value := range values {
			distance := abs(minus(value, target))
			a, b := distance, plus(distance, 1)
			if a%2 == 0 {
				a /= 2
			} else {
				b /= 2
			}
			sum = plus(sum, times(a, b))
		}
		return sum
	}
	return answer(min(cost(mean), cost(plus(mean, 1))))
}
