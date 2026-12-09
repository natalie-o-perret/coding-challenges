package aoc2016

import (
	"fmt"
	"math"
	"strconv"
	"strings"
)

type operand struct {
	register int
	literal  int64
}
type instruction struct {
	op    string
	x, y  operand
	arity int
}
type machineState struct {
	ip        int64
	registers [4]int64
	expected  int64
	code      string
}

func parseOperand(text string) operand {
	if len(text) == 1 && text[0] >= 'a' && text[0] <= 'd' {
		return operand{int(text[0] - 'a'), 0}
	}
	n, err := strconv.ParseInt(text, 10, 64)
	if err != nil {
		panic(fmt.Errorf("invalid operand %q: %w", text, err))
	}
	return operand{-1, n}
}

func parseProgram(text string) []instruction {
	var code []instruction
	for _, line := range strings.Split(text, "\n") {
		words := strings.Fields(line)
		if len(words) == 0 {
			continue
		}
		arity := 0
		switch words[0] {
		case "cpy", "jnz":
			arity = 2
		case "inc", "dec", "tgl", "out":
			arity = 1
		default:
			panic("unknown instruction: " + line)
		}
		if len(words) != arity+1 {
			panic("invalid instruction: " + line)
		}
		i := instruction{op: words[0], x: parseOperand(words[1]), y: operand{-1, 0}, arity: arity}
		if arity == 2 {
			i.y = parseOperand(words[2])
		}
		code = append(code, i)
	}
	if len(code) == 0 {
		panic("empty program")
	}
	return code
}

func checkedAdd(a, b int64) int64 {
	if (b > 0 && a > math.MaxInt64-b) || (b < 0 && a < math.MinInt64-b) {
		panic("assembunny integer overflow")
	}
	return a + b
}

func executeProgram(text string, initialA, initialC int64, clock, optimise bool) (int64, bool) {
	code := parseProgram(text)
	r := [4]int64{initialA, 0, initialC, 0}
	value := func(x operand) int64 {
		if x.register >= 0 {
			return r[x.register]
		}
		return x.literal
	}
	ip, emitted, expected := int64(0), int64(0), int64(0)
	seen := map[machineState]int64{}
	signature := fmt.Sprint(code)
	for ip >= 0 && ip < int64(len(code)) {
		if clock {
			state := machineState{ip, r, expected, signature}
			if previous, ok := seen[state]; ok {
				return r[0], emitted > previous
			}
			seen[state] = emitted
		}
		pc := int(ip)
		if optimise && pc+5 < len(code) {
			p, q, s, t, u, v := code[pc], code[pc+1], code[pc+2], code[pc+3], code[pc+4], code[pc+5]
			a, b, d := q.x.register, s.x.register, u.x.register
			if p.op == "cpy" && q.op == "inc" && s.op == "dec" && u.op == "dec" && t.op == "jnz" && t.x == s.x && t.y == (operand{-1, -2}) && v.op == "jnz" && v.x == u.x && v.y == (operand{-1, -5}) && p.y == s.x && a >= 0 && b >= 0 && d >= 0 && a != b && a != d && b != d && p.x != q.x && p.x != s.x && p.x != u.x && value(p.x) > 0 && r[d] > 0 {
				// Check live instructions and independent positive counters before skipping the loop.
				x := value(p.x)
				if x > math.MaxInt64/r[d] {
					panic("assembunny integer overflow")
				}
				r[a] = checkedAdd(r[a], x*r[d])
				r[b] = 0
				r[d] = 0
				ip = checkedAdd(ip, 6)
				continue
			}
		}
		if optimise && pc+2 < len(code) {
			p, q, s := code[pc], code[pc+1], code[pc+2]
			a, b := p.x.register, q.x.register
			if p.op == "inc" && q.op == "dec" && s.op == "jnz" && s.x == q.x && s.y == (operand{-1, -2}) && a >= 0 && b >= 0 && a != b && r[b] > 0 {
				r[a] = checkedAdd(r[a], r[b])
				r[b] = 0
				ip = checkedAdd(ip, 3)
				continue
			}
		}
		i := code[pc]
		jump := int64(1)
		switch i.op {
		case "cpy":
			if i.y.register >= 0 {
				r[i.y.register] = value(i.x)
			}
		case "inc":
			if i.x.register >= 0 {
				r[i.x.register] = checkedAdd(r[i.x.register], 1)
			}
		case "dec":
			if i.x.register >= 0 {
				r[i.x.register] = checkedAdd(r[i.x.register], -1)
			}
		case "jnz":
			if value(i.x) != 0 {
				jump = value(i.y)
			}
		case "tgl":
			delta := value(i.x)
			if delta >= -ip && delta < int64(len(code))-ip {
				target := checkedAdd(ip, delta)
				old := &code[int(target)]
				if old.arity == 1 {
					if old.op == "inc" {
						old.op = "dec"
					} else {
						old.op = "inc"
					}
				} else {
					if old.op == "jnz" {
						old.op = "cpy"
					} else {
						old.op = "jnz"
					}
				}
				signature = fmt.Sprint(code)
			}
		case "out":
			if clock {
				if value(i.x) != expected {
					return r[0], false
				}
				expected = 1 - expected
				emitted = checkedAdd(emitted, 1)
			}
		}
		if jump < -ip || jump >= int64(len(code))-ip {
			return r[0], false
		}
		ip = checkedAdd(ip, jump)
	}
	return r[0], false
}

func AssembunnyRun(text string, initialA, initialC int64) int64 {
	n, _ := executeProgram(text, initialA, initialC, false, true)
	return n
}
func AssembunnySolve(text string, initialC int64) int64 { return AssembunnyRun(text, 0, initialC) }
func IsClock(text string, seed int64) bool {
	_, ok := executeProgram(text, seed, 0, true, true)
	return ok
}
func ClockSeed(text string) int64 {
	for seed := int64(1); ; seed = checkedAdd(seed, 1) {
		if IsClock(text, seed) {
			return seed
		}
	}
}

func AssembunnySelfTest() {
	must := func(ok bool) {
		if !ok {
			panic("assembunny assertion failed")
		}
	}
	must(AssembunnySolve("cpy 41 a\ninc a\ninc a\ndec a\njnz a 2\ndec a", 0) == 42)
	must(AssembunnyRun("cpy 2 a\ntgl a\ntgl a\ntgl a\ncpy 1 a\ndec a\ndec a", 0, 0) == 3)
	must(AssembunnyRun("cpy 1 2\ninc 2\ninc a", 0, 0) == 1)
	must(AssembunnyRun("inc a\ntgl 9223372036854775807\ninc a\njnz 1 9223372036854775807", 0, 0) == 2)
	for _, code := range []string{"cpy 3 b\ncpy 2 d\ncpy b c\ninc a\ndec c\njnz c -2\ndec d\njnz d -5", "cpy 2 b\ncpy 2 d\ncpy b c\ninc b\ndec c\njnz c -2\ndec d\njnz d -5\ncpy b a", "cpy 3 b\ncpy 2 d\ntgl 2\ncpy b c\ninc a\ndec c\njnz c -2\ndec d\njnz d -5"} {
		a, _ := executeProgram(code, 0, 0, false, true)
		b, _ := executeProgram(code, 0, 0, false, false)
		must(a == b)
	}
	must(IsClock("out 0\nout 1\njnz 1 -2", 1))
	must(!IsClock("out 0\nout 1", 1))
	must(!IsClock("jnz 1 0", 1))
	must(!IsClock("cpy 100 b\nout 0\nout 1\ndec b\njnz b -3\nout 0\nout 0", 1))
	must(!IsClock("out 0\nout 1\ntgl -2\njnz 1 -3", 1))
	must(ClockSeed("dec a\nout a\ninc a\nout a\njnz 1 -4") == 1)
	must(ClockSeed("out 0\nout 1\njnz 1 -2") == 1)
}
