package solver

import (
	"fmt"
	"github.com/natalie-o-perret/coding-challenges/advent-of-code/2019/intcode"
	"strings"
)

type instruction struct {
	op   string
	s, t byte
}

func instructions(run bool) []instruction {
	var code []instruction
	for i, c := range []byte("ABC") {
		target := byte('T')
		if i == 0 {
			target = 'J'
		}
		code = append(code, instruction{"NOT", c, target})
		if i > 0 {
			code = append(code, instruction{"OR", 'T', 'J'})
		}
	}
	code = append(code, instruction{"AND", 'D', 'J'})
	if run {
		code = append(code, instruction{"NOT", 'E', 'T'}, instruction{"NOT", 'T', 'T'}, instruction{"OR", 'H', 'T'}, instruction{"AND", 'T', 'J'})
	}
	return code
}
func validate(code []instruction, run bool) {
	if len(code) > 15 {
		panic("too many spring instructions")
	}
	for mask := 0; mask < 512; mask++ {
		r := map[byte]bool{}
		for i := 0; i < 9; i++ {
			r[byte('A'+i)] = mask&(1<<uint(i)) != 0
		}
		expected := r['D'] && !(r['A'] && r['B'] && r['C']) && (!run || r['E'] || r['H'])
		for _, c := range code {
			a, b := r[c.s], r[c.t]
			switch c.op {
			case "NOT":
				r[c.t] = !a
			case "AND":
				r[c.t] = a && b
			case "OR":
				r[c.t] = a || b
			default:
				panic("invalid operation")
			}
		}
		if r['J'] != expected {
			panic("spring truth table failed")
		}
	}
}
func script(run bool) string {
	code := instructions(run)
	validate(code, run)
	var b strings.Builder
	for _, c := range code {
		fmt.Fprintf(&b, "%s %c %c\n", c.op, c.s, c.t)
	}
	if run {
		b.WriteString("RUN\n")
	} else {
		b.WriteString("WALK\n")
	}
	return b.String()
}
func Answer(text string, part2 bool) int64 {
	var inputs []int64
	for _, c := range script(part2) {
		inputs = append(inputs, int64(c))
	}
	r := intcode.Execute(intcode.Parse(text), inputs)
	if len(r) == 0 || r[len(r)-1] <= 255 {
		panic("springdroid did not report hull damage")
	}
	return r[len(r)-1]
}
func Checks() {
	intcode.SelfTest()
	validate(instructions(false), false)
	validate(instructions(true), true)
	if Answer("3,0,1001,0,256,0,4,0,99", false) != 334 || Answer("3,0,1001,0,256,0,4,0,99", true) != 334 {
		panic("springdroid check failed")
	}
}
