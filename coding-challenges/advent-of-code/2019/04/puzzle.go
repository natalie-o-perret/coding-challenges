package puzzle

import (
	"strconv"
	"strings"
)

func Valid(number, part int) bool {
	d := strconv.Itoa(number)
	if len(d) != 6 {
		return false
	}
	pair := false
	for i := 0; i < len(d); {
		if i > 0 && d[i] < d[i-1] {
			return false
		}
		j := i + 1
		for j < len(d) && d[j] == d[i] {
			j++
		}
		if part == 1 && j-i >= 2 || part == 2 && j-i == 2 {
			pair = true
		}
		i = j
	}
	return pair
}
func Solve(text string, part int) int64 {
	bounds := strings.Split(strings.TrimSpace(text), "-")
	if len(bounds) != 2 {
		panic("invalid range")
	}
	lo, e1 := strconv.Atoi(bounds[0])
	hi, e2 := strconv.Atoi(bounds[1])
	if e1 != nil || e2 != nil || lo < 100000 || hi > 999999 || lo > hi {
		panic("invalid range")
	}
	var total int64
	for n := lo; n <= hi; n++ {
		if Valid(n, part) {
			total++
		}
	}
	return total
}
func Check() bool {
	return Valid(111111, 1) && !Valid(223450, 1) && !Valid(123789, 1) && !Valid(111111, 2) && Valid(112233, 2) && Valid(111122, 2) && !Valid(123444, 2)
}
