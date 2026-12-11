package puzzle

import "github.com/natalie-o-perret/coding-challenges/advent-of-code/2019/intcode"

func Alarm(program []int64, noun, verb int64) int64 {
	vm := intcode.New(program)
	vm.Memory[1] = noun
	vm.Memory[2] = verb
	for {
		e := vm.Run()
		switch e.State {
		case intcode.Halted:
			return vm.Memory[0]
		case intcode.Blocked:
			panic("unexpected input")
		}
	}
}
func Search(program []int64, target int64) int64 {
	for noun := int64(0); noun < 100; noun++ {
		for verb := int64(0); verb < 100; verb++ {
			if Alarm(program, noun, verb) == target {
				return 100*noun + verb
			}
		}
	}
	panic("no noun and verb")
}
func Solve(text string, part int) int64 {
	program := intcode.Parse(text)
	if part == 1 {
		return Alarm(program, 12, 2)
	}
	return Search(program, 19690720)
}
func Check() bool {
	return Alarm([]int64{1, 0, 0, 0, 99}, 0, 0) == 2 && Search([]int64{1, 0, 0, 0, 99}, 2) == 0
}
