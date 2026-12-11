package solver

import (
	"fmt"
	"slices"
	"strconv"
	"strings"
)

type State struct {
	IP      int
	A, B, C uint64
}

func Run(p []int, a, b, c uint64, cap int) []int {
	ip := 0
	output := []int{}
	seen := map[State]bool{}
	for ip < len(p) {
		state := State{ip, a, b, c}
		if seen[state] {
			return nil
		}
		seen[state] = true
		if ip+1 >= len(p) {
			panic("Truncated instruction")
		}
		op, v := p[ip], p[ip+1]
		if (op == 0 || op == 2 || op == 5 || op == 6 || op == 7) && v == 7 {
			panic("Invalid combo")
		}
		combo := uint64(0)
		if v < 4 {
			combo = uint64(v)
		} else if v == 4 {
			combo = a
		} else if v == 5 {
			combo = b
		} else if v == 6 {
			combo = c
		}
		divided := a >> combo
		next := ip + 2
		switch op {
		case 0:
			a = divided
		case 1:
			b ^= uint64(v)
		case 2:
			b = combo % 8
		case 3:
			if a != 0 {
				next = v
			}
		case 4:
			b ^= c
		case 5:
			output = append(output, int(combo%8))
			if len(output) > cap {
				return nil
			}
		case 6:
			b = divided
		case 7:
			c = divided
		default:
			panic("Invalid opcode")
		}
		ip = next
	}
	return output
}
func LoopShift(p []int) int {
	if len(p) < 2 || p[len(p)-2] != 3 || p[len(p)-1] != 0 {
		return 0
	}
	b, c, shifts, shift, outputs := false, false, 0, 0, 0
	for i := 0; i < len(p)-2; i += 2 {
		op, v := p[i], p[i+1]
		combo := op == 0 || op == 2 || op == 5 || op == 6 || op == 7
		if op == 3 || combo && (v == 5 && !b || v == 6 && !c) || op == 1 && !b || op == 4 && !(b && c) {
			return 0
		}
		if op == 0 {
			if v < 1 || v > 3 {
				return 0
			}
			shifts++
			shift = v
		}
		if op == 1 || op == 2 || op == 4 || op == 6 {
			b = true
		}
		if op == 7 {
			c = true
		}
		if op == 5 {
			outputs++
		}
	}
	if shifts == 1 && outputs == 1 {
		return shift
	}
	return 0
}
func Quine(p []int, b, c uint64) uint64 {
	shift := LoopShift(p)
	answer := uint64(1)
	if shift > 0 {
		// A loses shift bits and B/C have no incoming reads, so upper chunks reproduce suffixes.
		candidates := []uint64{0}
		for i := len(p) - 1; i >= 0; i-- {
			next := []uint64{}
			for _, high := range candidates {
				if high > ^uint64(0)>>shift {
					continue
				}
				for low := uint64(0); low < 1<<shift; low++ {
					a := high<<shift | low
					out := Run(p, a, b, c, len(p)-i)
					if out != nil && slices.Equal(out, p[i:]) {
						next = append(next, a)
					}
				}
			}
			if len(next) == 0 {
				panic("No quine within uint64")
			}
			candidates = next
		}
		answer = slices.Min(candidates)
	} else {
		// shortcut: unusual loops use exhaustive search, add symbolic execution if needed for speed.
		for {
			out := Run(p, answer, b, c, len(p))
			if out != nil && slices.Equal(out, p) {
				break
			}
			if answer == ^uint64(0) {
				panic("Search exhausted uint64")
			}
			answer++
		}
	}
	if !slices.Equal(Run(p, answer, b, c, len(p)), p) {
		panic("Verification failed")
	}
	return answer
}
func Solve(text string, part int) string {
	lines := []string{}
	for _, line := range strings.Split(strings.TrimSpace(text), "\n") {
		if strings.TrimSpace(line) != "" {
			lines = append(lines, strings.TrimSpace(line))
		}
	}
	if len(lines) != 4 {
		panic("Invalid VM input")
	}
	var regs [3]uint64
	for i, name := range []string{"Register A: ", "Register B: ", "Register C: "} {
		token, ok := strings.CutPrefix(lines[i], name)
		if !ok {
			panic("Invalid register")
		}
		n, e := strconv.ParseUint(token, 10, 64)
		if e != nil {
			panic(e)
		}
		regs[i] = n
	}
	code, ok := strings.CutPrefix(lines[3], "Program: ")
	if !ok {
		panic("Missing program")
	}
	p := []int{}
	for _, token := range strings.Split(code, ",") {
		v, e := strconv.Atoi(token)
		if e != nil || v < 0 || v > 7 {
			panic("Invalid instruction")
		}
		p = append(p, v)
	}
	if len(p)%2 != 0 {
		panic("Odd program length")
	}
	for i := 0; i < len(p); i += 2 {
		op := p[i]
		if (op == 0 || op == 2 || op == 5 || op == 6 || op == 7) && p[i+1] == 7 {
			panic("Invalid combo")
		}
	}
	if part == 2 {
		return fmt.Sprint(Quine(p, regs[1], regs[2]))
	}
	out := Run(p, regs[0], regs[1], regs[2], int(^uint(0)>>1))
	if out == nil {
		panic("Non-terminating program")
	}
	tokens := []string{}
	for _, v := range out {
		tokens = append(tokens, strconv.Itoa(v))
	}
	return strings.Join(tokens, ",")
}
