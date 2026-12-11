package solver

import (
	"strconv"
	"strings"
)

func Parse(text string) []int {
	var p []int
	for _, c := range strings.TrimSpace(text) {
		if c < '0' || c > '9' {
			panic("Invalid signal")
		}
		p = append(p, int(c-'0'))
	}
	if len(p) == 0 {
		panic("Empty signal")
	}
	return p
}
func Transform(digits []int, repeats, phases, offset, width int) string {
	size := len(digits) * repeats
	if repeats < 1 || phases < 0 || offset < 0 || offset+width > size {
		panic("Invalid signal bounds")
	}
	values := make([]int, size-offset)
	for i := range values {
		values[i] = digits[(i+offset)%len(digits)]
	}
	for phase := 0; phase < phases; phase++ {
		if offset >= size/2 {
			sum := 0
			for i := len(values) - 1; i >= 0; i-- {
				sum = (sum + values[i]) % 10
				values[i] = sum
			}
		} else {
			prefix := make([]int64, len(values)+1)
			for i, x := range values {
				prefix[i+1] = prefix[i] + int64(x)
			}
			next := make([]int, len(values))
			for i := offset; i < size; i++ {
				step := i + 1
				var sum int64
				for start := i; start < size; start += 4 * step {
					sum += prefix[min(size, start+step)-offset] - prefix[start-offset]
					negative := start + 2*step
					if negative < size {
						sum -= prefix[min(size, negative+step)-offset] - prefix[negative-offset]
					}
				}
				if sum < 0 {
					sum = -sum
				}
				next[i-offset] = int(sum % 10)
			}
			values = next
		}
	}
	var out strings.Builder
	for _, n := range values[:width] {
		out.WriteString(strconv.Itoa(n))
	}
	return out.String()
}
func Solve(text string, part int) string {
	p := Parse(text)
	if part == 1 {
		return Transform(p, 1, 100, 0, 8)
	}
	if len(p) < 7 {
		panic("Missing offset")
	}
	offset := 0
	for _, d := range p[:7] {
		offset = 10*offset + d
	}
	return Transform(p, 10000, 100, offset, 8)
}
func SelfTest() {
	p := Parse("12345678")
	if Transform(p, 1, 4, 0, 8) != "01029498" || Transform(p, 1, 1, 4, 4) != "6158" || Transform(p, 1, 4, 1, 7) != "1029498" {
		panic("FFT assertion failed")
	}
}
