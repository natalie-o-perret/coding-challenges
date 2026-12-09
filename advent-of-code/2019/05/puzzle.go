package puzzle

import "github.com/natalie-o-perret/coding-challenges/advent-of-code/2019/intcode"

func Solve(text string, part int) int64 {
	input := int64(1)
	if part == 2 {
		input = 5
	}
	out := intcode.Execute(intcode.Parse(text), []int64{input})
	if len(out) == 0 {
		panic("no diagnostic output")
	}
	if part == 1 {
		for _, n := range out[:len(out)-1] {
			if n != 0 {
				panic("failed diagnostic")
			}
		}
	}
	return out[len(out)-1]
}
func Check() bool {
	return Solve("3,0,4,0,99", 1) == 1 && Solve("3,0,4,0,99", 2) == 5 && intcode.Execute([]int64{3, 9, 8, 9, 10, 9, 4, 9, 99, -1, 8}, []int64{8})[0] == 1
}
