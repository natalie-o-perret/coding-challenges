package solver

import "github.com/natalie-o-perret/coding-challenges/advent-of-code/2019/intcode"

func Network(program []int64, part2 bool, count int) int64 {
	if count <= 0 {
		panic("empty network")
	}
	machines := make([]*intcode.VM, count)
	buffers := make([][]int64, count)
	for i := range machines {
		machines[i] = intcode.New(program)
		machines[i].Inputs = append(machines[i].Inputs, int64(i))
	}
	var nat [2]int64
	var lastY int64
	hasNat, hasLast := false, false
	for {
		activity := false
		for i, vm := range machines {
			activity = activity || len(vm.Inputs) > 0
			fedIdle, done := false, false
			for !done {
				e := vm.Run()
				switch e.State {
				case intcode.Output:
					activity = true
					buffers[i] = append(buffers[i], e.Value)
					if len(buffers[i]) == 3 {
						target, x, y := buffers[i][0], buffers[i][1], buffers[i][2]
						buffers[i] = buffers[i][:0]
						if target == 255 {
							if !part2 {
								return y
							}
							nat = [2]int64{x, y}
							hasNat = true
						} else if target >= 0 && target < int64(count) {
							machines[target].Inputs = append(machines[target].Inputs, x, y)
						} else {
							panic("invalid packet address")
						}
					}
				case intcode.Blocked:
					if fedIdle {
						done = true
					} else {
						vm.Inputs = append(vm.Inputs, -1)
						fedIdle = true
					}
				case intcode.Halted:
					panic("NIC halted")
				case intcode.Running:
				}
			}
		}
		idle := !activity
		for i, vm := range machines {
			idle = idle && len(vm.Inputs) == 0 && len(buffers[i]) == 0
		}
		if idle && hasNat {
			machines[0].Inputs = append(machines[0].Inputs, nat[0], nat[1])
			if hasLast && lastY == nat[1] {
				return nat[1]
			}
			lastY = nat[1]
			hasLast = true
		}
	}
}
func Answer(text string, part2 bool) int64 { return Network(intcode.Parse(text), part2, 50) }
func Checks() {
	intcode.SelfTest()
	p := intcode.Parse("3,100,104,255,4,100,4,100,3,101,1008,101,-1,102,1005,102,8,3,103,104,255,1001,101,1,101,4,101,4,103,1105,1,8")
	if Network(p, false, 2) != 0 || Network(p, true, 2) != 1 || Network(p, true, 1) != 0 {
		panic("NAT check failed")
	}
}
