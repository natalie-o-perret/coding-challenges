package puzzle

import (
	"github.com/natalie-o-perret/coding-challenges/advent-of-code/2019/intcode"
	"slices"
)

func Solve(text string, part int) int64 {
	out := intcode.Execute(intcode.Parse(text), []int64{int64(part)})
	if len(out) == 0 {
		panic("no BOOST output")
	}
	return out[len(out)-1]
}
func Check() bool {
	quine := []int64{109, 1, 204, -1, 1001, 100, 1, 100, 1008, 100, 16, 101, 1006, 101, 0, 99}
	return slices.Equal(intcode.Execute(quine, nil), quine) && intcode.Execute([]int64{1102, 34915192, 34915192, 7, 4, 7, 99, 0}, nil)[0] == 1219070632396864 && Solve("109,1,203,2,204,2,99", 2) == 2
}
