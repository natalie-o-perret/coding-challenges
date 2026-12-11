package aoc2021

func Day01(source string, part int) string {
	values := []int{}
	for _, line := range lines(source) {
		values = append(values, number(line))
	}
	gap := 1
	if part == 2 {
		gap = 3
	}
	count := 0
	for i := gap; i < len(values); i++ {
		if values[i] > values[i-gap] {
			count++
		}
	}
	return answer(count)
}
