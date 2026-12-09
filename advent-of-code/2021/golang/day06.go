package aoc2021

import "math/big"

func Population(source string, days int) string {
	counts := [9]big.Int{}
	for _, timer := range csv(source) {
		require(timer >= 0 && timer <= 8, "timer outside 0..8")
		counts[timer].Add(&counts[timer], big.NewInt(1))
	}
	for day := 0; day < days; day++ {
		next := [9]big.Int{}
		for timer := 1; timer < 9; timer++ {
			next[timer-1].Set(&counts[timer])
		}
		next[6].Add(&next[6], &counts[0])
		next[8].Set(&counts[0])
		counts = next
	}
	total := new(big.Int)
	for i := range counts {
		total.Add(total, &counts[i])
	}
	return total.String()
}

func Day06(source string, part int) string {
	days := 80
	if part == 2 {
		days = 256
	}
	return Population(source, days)
}
