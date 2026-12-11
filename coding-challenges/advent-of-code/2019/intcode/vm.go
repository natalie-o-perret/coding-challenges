package intcode

import (
	"math"
	"strconv"
	"strings"
)

type State int

const (
	Output State = iota
	Blocked
	Halted
	Running
)

type Event struct {
	State State
	Value int64
}

type VM struct {
	Memory   map[int64]int64
	Inputs   []int64
	IP, Base int64
	Halted   bool
}

func Parse(source string) []int64 {
	words := strings.Split(strings.TrimSpace(source), ",")
	program := make([]int64, len(words))
	for i, word := range words {
		value, err := strconv.ParseInt(strings.TrimSpace(word), 10, 64)
		if err != nil {
			panic(err)
		}
		program[i] = value
	}
	return program
}

func New(program []int64) *VM {
	vm := &VM{Memory: make(map[int64]int64)}
	for i, value := range program {
		vm.Memory[int64(i)] = value
	}
	return vm
}

func (vm *VM) Clone() *VM {
	other := New(nil)
	for address, value := range vm.Memory {
		other.Memory[address] = value
	}
	other.Inputs = append([]int64(nil), vm.Inputs...)
	other.IP, other.Base, other.Halted = vm.IP, vm.Base, vm.Halted
	return other
}

func (vm *VM) Read(address int64) int64 {
	if address < 0 {
		panic("negative Intcode address")
	}
	return vm.Memory[address]
}

func (vm *VM) Write(address, value int64) {
	if address < 0 {
		panic("negative Intcode address")
	}
	vm.Memory[address] = value
}

func add(a, b int64) int64 {
	if (b > 0 && a > math.MaxInt64-b) || (b < 0 && a < math.MinInt64-b) {
		panic("Intcode addition overflow")
	}
	return a + b
}

func multiply(a, b int64) int64 {
	if (a == math.MinInt64 && b == -1) || (b == math.MinInt64 && a == -1) {
		panic("Intcode multiplication overflow")
	}
	value := a * b
	if a != 0 && value/a != b {
		panic("Intcode multiplication overflow")
	}
	return value
}

func (vm *VM) address(instruction int64, offset int, writing bool) int64 {
	divisor := int64(100)
	for i := 1; i < offset; i++ {
		divisor *= 10
	}
	raw := vm.Read(add(vm.IP, int64(offset)))
	var address int64
	switch instruction / divisor % 10 {
	case 0:
		address = raw
	case 2:
		address = add(vm.Base, raw)
	case 1:
		if writing {
			panic("invalid Intcode write mode")
		}
		address = add(vm.IP, int64(offset))
	default:
		panic("invalid Intcode parameter mode")
	}
	if address < 0 {
		panic("negative Intcode address")
	}
	return address
}

func (vm *VM) value(instruction int64, offset int) int64 {
	return vm.Read(vm.address(instruction, offset, false))
}

func (vm *VM) Run() Event {
	for {
		event := vm.RunLimited(math.MaxInt)
		if event.State != Running {
			return event
		}
	}
}

func (vm *VM) RunLimited(budget int) Event {
	if vm.Halted {
		return Event{State: Halted}
	}
	for step := 0; step < budget; step++ {
		instruction := vm.Read(vm.IP)
		if instruction < 0 {
			panic("negative Intcode instruction")
		}
		opcode := instruction % 100
		switch opcode {
		case 99:
			vm.Halted = true
			return Event{State: Halted}
		case 1, 2, 7, 8:
			a, b := vm.value(instruction, 1), vm.value(instruction, 2)
			target := vm.address(instruction, 3, true)
			var value int64
			switch opcode {
			case 1:
				value = add(a, b)
			case 2:
				value = multiply(a, b)
			case 7:
				if a < b {
					value = 1
				}
			case 8:
				if a == b {
					value = 1
				}
			}
			vm.Write(target, value)
			vm.IP = add(vm.IP, 4)
		case 3:
			target := vm.address(instruction, 1, true)
			if len(vm.Inputs) == 0 {
				return Event{State: Blocked}
			}
			vm.Write(target, vm.Inputs[0])
			vm.Inputs = vm.Inputs[1:]
			vm.IP = add(vm.IP, 2)
		case 4:
			value := vm.value(instruction, 1)
			vm.IP = add(vm.IP, 2)
			return Event{Output, value}
		case 5, 6:
			a, b := vm.value(instruction, 1), vm.value(instruction, 2)
			if (a != 0) == (opcode == 5) {
				if b < 0 {
					panic("negative Intcode jump")
				}
				vm.IP = b
			} else {
				vm.IP = add(vm.IP, 3)
			}
		case 9:
			vm.Base = add(vm.Base, vm.value(instruction, 1))
			vm.IP = add(vm.IP, 2)
		default:
			panic("invalid Intcode opcode")
		}
	}
	return Event{State: Running}
}

func Execute(program, inputs []int64) []int64 {
	vm := New(program)
	vm.Inputs = append(vm.Inputs, inputs...)
	var outputs []int64
	for {
		event := vm.Run()
		switch event.State {
		case Output:
			outputs = append(outputs, event.Value)
		case Halted:
			return outputs
		default:
			panic("Intcode requested more input")
		}
	}
}

func SelfTest() {
	check := func(ok bool) {
		if !ok {
			panic("Intcode self-test failed")
		}
	}
	compare := Parse("3,21,1008,21,8,20,1005,20,22,107,8,21,20,1006,20,31,1106,0,36,98,0,0,1002,21,125,20,4,20,1105,1,46,104,999,1105,1,46,1101,1000,1,20,4,20,1105,1,46,98,99")
	for i, input := range []int64{7, 8, 9} {
		check(Execute(compare, []int64{input})[0] == int64(999+i))
	}
	queued := New([]int64{3, 0, 3, 1, 4, 0, 4, 1, 99})
	queued.Inputs = []int64{42, 9}
	copied := queued.Clone()
	check(queued.Run() == Event{Output, 42})
	check(copied.Run() == Event{Output, 42})
	check(queued.Run() == Event{Output, 9})
	check(copied.Run() == Event{Output, 9})
	quine := Parse("109,1,204,-1,1001,100,1,100,1008,100,16,101,1006,101,0,99")
	output := Execute(quine, nil)
	check(len(output) == len(quine))
	for i, v := range output {
		check(v == quine[i])
	}
	check(Execute(Parse("1102,34915192,34915192,7,4,7,99,0"), nil)[0] == 1219070632396864)
	vm := New(Parse("109,1000000000,203,7,204,7,99"))
	check(vm.Run().State == Blocked)
	branch := vm.Clone()
	vm.Inputs = append(vm.Inputs, 42)
	branch.Inputs = append(branch.Inputs, 9)
	check(vm.Run() == Event{Output, 42})
	check(branch.Run() == Event{Output, 9})
	check(vm.Run().State == Halted && vm.Run().State == Halted)
	check(Execute([]int64{4, 1000000000, 99}, nil)[0] == 0)
	check(New([]int64{1105, 1, 0}).RunLimited(10).State == Running)
	for _, bad := range [][]int64{{42}, {103, 0, 99}, {109, -1, 204, 0, 99}, {1105, 1, -1}} {
		rejected := func() (rejected bool) { defer func() { rejected = recover() != nil }(); New(bad).Run(); return }()
		check(rejected)
	}
}
