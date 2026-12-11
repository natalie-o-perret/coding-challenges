package puzzle

import "github.com/natalie-o-perret/coding-challenges/advent-of-code/2019/intcode"

func signal(program, phases []int64, feedback bool) int64 {
	if !feedback {
		var value int64
		for _, p := range phases {
			out := intcode.Execute(program, []int64{p, value})
			if len(out) == 0 {
				panic("no output")
			}
			value = out[len(out)-1]
		}
		return value
	}
	machines := make([]*intcode.VM, 5)
	for i, p := range phases {
		machines[i] = intcode.New(program)
		machines[i].Inputs = append(machines[i].Inputs, p)
	}
	machines[0].Inputs = append(machines[0].Inputs, 0)
	var last int64
	have := false
	for !machines[4].Halted {
		progress := false
		for i, vm := range machines {
			if vm.Halted {
				continue
			}
			e := vm.Run()
			switch e.State {
			case intcode.Output:
				j := (i + 1) % 5
				machines[j].Inputs = append(machines[j].Inputs, e.Value)
				if i == 4 {
					last = e.Value
					have = true
				}
				progress = true
			case intcode.Halted:
				progress = true
			}
		}
		if !progress && !machines[4].Halted {
			panic("amplifier deadlock")
		}
	}
	if !have {
		panic("no feedback output")
	}
	return last
}
func permutations(program, phases []int64, index int, feedback bool, best *int64) {
	if index == len(phases) {
		*best = max(*best, signal(program, phases, feedback))
		return
	}
	for i := index; i < len(phases); i++ {
		phases[index], phases[i] = phases[i], phases[index]
		permutations(program, phases, index+1, feedback, best)
		phases[index], phases[i] = phases[i], phases[index]
	}
}
func Solve(text string, part int) int64 {
	phases := []int64{0, 1, 2, 3, 4}
	if part == 2 {
		phases = []int64{5, 6, 7, 8, 9}
	}
	best := int64(-1 << 63)
	permutations(intcode.Parse(text), phases, 0, part == 2, &best)
	return best
}
func Check() bool {
	return Solve("3,15,3,16,1002,16,10,16,1,16,15,15,4,15,99,0,0", 1) == 43210 && Solve("3,26,1001,26,-4,26,3,27,1002,27,2,27,1,27,26,27,4,27,1001,28,-1,28,1005,28,6,99,0,0,5", 2) == 139629729
}
