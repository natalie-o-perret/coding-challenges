package common

import (
	"math"
	"strconv"
	"strings"
)

type vmOperand struct {
	register int
	literal  int64
}
type vmInstruction struct {
	op   string
	x, y vmOperand
}

func vmArg(token string) vmOperand {
	if len(token) == 1 && token[0] >= 'a' && token[0] <= 'z' {
		return vmOperand{int(token[0] - 'a'), 0}
	}
	digits := strings.TrimPrefix(strings.TrimPrefix(token, "+"), "-")
	if digits == "" {
		panic("Invalid operand")
	}
	for _, c := range digits {
		if c < '0' || c > '9' {
			panic("Invalid operand")
		}
	}
	n, err := strconv.ParseInt(token, 10, 64)
	if err != nil {
		panic(err)
	}
	return vmOperand{-1, n}
}

func vmParse(source string) []vmInstruction {
	var program []vmInstruction
	for _, line := range strings.Split(source, "\n") {
		parts := strings.Fields(line)
		if len(parts) == 0 {
			continue
		}
		op := parts[0]
		switch op {
		case "snd", "rcv", "set", "add", "sub", "mul", "mod", "jgz", "jnz":
		default:
			panic("Invalid instruction")
		}
		arity := 3
		if op == "snd" || op == "rcv" {
			arity = 2
		}
		if len(parts) != arity {
			panic("Invalid instruction arity")
		}
		x, y := vmArg(parts[1]), vmOperand{-1, 0}
		if arity == 3 {
			y = vmArg(parts[2])
		}
		switch op {
		case "set", "add", "sub", "mul", "mod":
			if x.register < 0 {
				panic("Destination must be a register")
			}
		}
		program = append(program, vmInstruction{op, x, y})
	}
	return program
}

func vmValue(arg vmOperand, registers *[26]int64) int64 {
	if arg.register >= 0 {
		return registers[arg.register]
	}
	return arg.literal
}

func vmAdd(a, b int64) int64 {
	if b > 0 && a > math.MaxInt64-b || b < 0 && a < math.MinInt64-b {
		panic("Integer overflow")
	}
	return a + b
}
func vmSub(a, b int64) int64 {
	if b > 0 && a < math.MinInt64+b || b < 0 && a > math.MaxInt64+b {
		panic("Integer overflow")
	}
	return a - b
}
func vmMul(a, b int64) int64 {
	if a == math.MinInt64 && b == -1 || b == math.MinInt64 && a == -1 {
		panic("Integer overflow")
	}
	n := a * b
	if a != 0 && n/a != b {
		panic("Integer overflow")
	}
	return n
}

func vmAdvance(ins vmInstruction, registers *[26]int64, ip int64) int64 {
	a, b := vmValue(ins.x, registers), vmValue(ins.y, registers)
	step := int64(1)
	switch ins.op {
	case "set":
		registers[ins.x.register] = b
	case "add":
		registers[ins.x.register] = vmAdd(a, b)
	case "sub":
		registers[ins.x.register] = vmSub(a, b)
	case "mul":
		registers[ins.x.register] = vmMul(a, b)
	case "mod":
		if b == 0 {
			panic("Modulo by zero")
		}
		registers[ins.x.register] = a % b
	case "jgz":
		if a > 0 {
			step = b
		}
	case "jnz":
		if a != 0 {
			step = b
		}
	default:
		panic("Unexpected message instruction")
	}
	return vmAdd(ip, step)
}

func Recover(source string) int64 {
	program := vmParse(source)
	registers := [26]int64{}
	ip, sound, heard := int64(0), int64(0), false
	for ip >= 0 && ip < int64(len(program)) {
		ins := program[ip]
		switch ins.op {
		case "snd":
			sound, heard, ip = vmValue(ins.x, &registers), true, vmAdd(ip, 1)
		case "rcv":
			if vmValue(ins.x, &registers) != 0 {
				if !heard {
					panic("Recovery before sound")
				}
				return sound
			}
			ip = vmAdd(ip, 1)
		default:
			ip = vmAdvance(ins, &registers, ip)
		}
	}
	panic("Program terminated without recovery")
}

func Duet(source string) int64 {
	program := vmParse(source)
	for _, ins := range program {
		if ins.op == "rcv" && ins.x.register < 0 {
			panic("Receive destination must be a register")
		}
	}
	registers := [2][26]int64{}
	registers[1]['p'-'a'] = 1
	queues := [2][]int64{}
	heads := [2]int{}
	ips, sent := [2]int64{}, [2]int64{}
	for {
		progress := false
		for p := range 2 {
			ip := ips[p]
			if ip < 0 || ip >= int64(len(program)) {
				continue
			}
			ins := program[ip]
			switch ins.op {
			case "rcv":
				if heads[p] == len(queues[p]) {
					continue
				}
				registers[p][ins.x.register] = queues[p][heads[p]]
				heads[p]++
				if heads[p] == len(queues[p]) {
					queues[p] = nil
					heads[p] = 0
				}
				ips[p] = vmAdd(ip, 1)
			case "snd":
				queues[1-p] = append(queues[1-p], vmValue(ins.x, &registers[p]))
				sent[p] = vmAdd(sent[p], 1)
				ips[p] = vmAdd(ip, 1)
			default:
				ips[p] = vmAdvance(ins, &registers[p], ip)
			}
			progress = true
		}
		if !progress {
			return sent[1]
		}
	}
}

func vmExecute(program []vmInstruction, initial int64) (int64, int64) {
	for _, ins := range program {
		if ins.op == "snd" || ins.op == "rcv" {
			panic("Message instruction in coprocessor")
		}
	}
	registers := [26]int64{}
	registers[0] = initial
	ip, count := int64(0), int64(0)
	for ip >= 0 && ip < int64(len(program)) {
		ins := program[ip]
		if ins.op == "mul" {
			count = vmAdd(count, 1)
		}
		ip = vmAdvance(ins, &registers, ip)
	}
	return count, registers['h'-'a']
}

func MulCount(source string) int64 { count, _ := vmExecute(vmParse(source), 0); return count }

const vmTemplate = `set b 0
set c b
jnz a 2
jnz 1 5
mul b 0
sub b 0
set c b
sub c 0
set f 1
set d 2
set e 2
set g d
mul g e
sub g b
jnz g 2
set f 0
sub e -1
set g e
sub g b
jnz g -8
sub d -1
set g d
sub g b
jnz g -13
jnz f 2
sub h -1
set g b
sub g c
jnz g 2
jnz 1 3
sub b 0
jnz 1 -23`

func vmComposite(n int64) bool {
	for d := int64(2); d <= n/d; d++ {
		if n%d == 0 {
			return true
		}
	}
	return false
}

func Coprocessor(source string) int64 {
	program, template := vmParse(source), vmParse(vmTemplate)
	matches := len(program) == len(template)
	if matches {
		for i, ins := range program {
			expected := template[i]
			varying := i == 0 || i == 4 || i == 5 || i == 7 || i == 30
			if ins.op != expected.op || ins.x != expected.x || varying && ins.y.register >= 0 || !varying && ins.y != expected.y {
				matches = false
				break
			}
		}
	}
	// Negation can overflow even when the program exits before the increment.
	if matches && program[30].y.literal != math.MinInt64 {
		start := vmSub(vmMul(program[0].y.literal, program[4].y.literal), program[5].y.literal)
		end, step := vmSub(start, program[7].y.literal), vmSub(0, program[30].y.literal)
		// The complete template and terminating bounds prove the factor-loop rewrite.
		if start >= 3 && end >= start && step > 0 && (end-start)%step == 0 {
			count := int64(0)
			for n := start; ; n = vmAdd(n, step) {
				if vmComposite(n) {
					count = vmAdd(count, 1)
				}
				if n == end {
					return count
				}
			}
		}
	}
	_, h := vmExecute(program, 1)
	return h
}
