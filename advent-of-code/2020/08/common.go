package day08

import (
	"regexp"
	"strconv"
	"strings"
)

type instruction struct {
	op string
	n  int64
}

func Solve(text string, part int) int64 {
	pattern := regexp.MustCompile(`^(acc|jmp|nop) ([+-][0-9]+)$`)
	var code []instruction
	for _, line := range strings.Split(strings.TrimSuffix(strings.ReplaceAll(text, "\r\n", "\n"), "\n"), "\n") {
		m := pattern.FindStringSubmatch(line)
		if m == nil {
			panic("invalid instruction")
		}
		n, e := strconv.ParseInt(m[2], 10, 64)
		if e != nil {
			panic(e)
		}
		code = append(code, instruction{m[1], n})
	}
	add := func(a, b int64) (int64, bool) {
		if (b > 0 && a > 9223372036854775807-b) || (b < 0 && a < (-9223372036854775807-1)-b) {
			return 0, false
		}
		return a + b, true
	}
	run := func(flip int) (bool, int64, int64) {
		seen := make([]bool, len(code))
		var pc, acc int64
		for pc >= 0 && pc < int64(len(code)) && !seen[pc] {
			seen[pc] = true
			op, n := code[pc].op, code[pc].n
			if int(pc) == flip {
				if op == "jmp" {
					op = "nop"
				} else {
					op = "jmp"
				}
			}
			if op == "acc" {
				next, ok := add(acc, n)
				if !ok {
					return false, acc, -1
				}
				acc = next
			}
			if op == "jmp" {
				next, ok := add(pc, n)
				if !ok {
					return false, acc, -1
				}
				pc = next
			} else {
				pc++
			}
		}
		return pc == int64(len(code)), acc, pc
	}
	if part == 1 {
		_, acc, pc := run(-1)
		if pc < 0 || pc > int64(len(code)) {
			panic("invalid program counter")
		}
		return acc
	}
	for i, c := range code {
		if c.op != "acc" {
			done, acc, _ := run(i)
			if done {
				return acc
			}
		}
	}
	panic("no repair")
}
