package device

import (
	"fmt"
	"math"
	"math/bits"
	"strconv"
	"strings"
)

var ops = strings.Fields("addr addi mulr muli banr bani borr bori setr seti gtir gtri gtrr eqir eqri eqrr")

type ins [4]int64

func ra(o int64) bool { return o <= 8 || o == 11 || o == 12 || o == 14 || o == 15 }
func rb(o int64) bool {
	return o == 0 || o == 2 || o == 4 || o == 6 || o == 10 || o == 12 || o == 13 || o == 15
}
func add(a, b int64) int64 {
	if b > 0 && a > math.MaxInt64-b || b < 0 && a < math.MinInt64-b {
		panic("overflow")
	}
	return a + b
}
func mul(a, b int64) int64 {
	if a == 0 || b == 0 {
		return 0
	}
	if a == math.MinInt64 && b == -1 || b == math.MinInt64 && a == -1 {
		panic("overflow")
	}
	v := a * b
	if v/b != a {
		panic("overflow")
	}
	return v
}
func apply(v ins, r []int64) bool {
	o, a, b, c := v[0], v[1], v[2], v[3]
	valid := func(x int64) bool { return x >= 0 && x < int64(len(r)) }
	if o < 0 || o > 15 || !valid(c) || ra(o) && !valid(a) || rb(o) && !valid(b) {
		return false
	}
	x, y := a, b
	if ra(o) {
		x = r[a]
	}
	if rb(o) {
		y = r[b]
	}
	var v2 int64
	switch {
	case o < 2:
		v2 = add(x, y)
	case o < 4:
		v2 = mul(x, y)
	case o < 6:
		v2 = x & y
	case o < 8:
		v2 = x | y
	case o < 10:
		v2 = x
	case o < 13:
		if x > y {
			v2 = 1
		}
	default:
		if x == y {
			v2 = 1
		}
	}
	r[c] = v2
	return true
}
func number(s string) int64 {
	v, e := strconv.ParseInt(s, 10, 64)
	if e != nil {
		panic(e)
	}
	return v
}
func nums(s string) []int64 {
	var w []string
	if strings.HasPrefix(s, "Before:") || strings.HasPrefix(s, "After:") {
		body := strings.TrimSpace(strings.SplitN(s, ":", 2)[1])
		ensure(strings.HasPrefix(body, "[") && strings.HasSuffix(body, "]"))
		w = strings.Split(body[1:len(body)-1], ",")
	} else {
		w = strings.Fields(s)
	}
	ensure(len(w) == 4)
	r := make([]int64, 4)
	for i, s := range w {
		r[i] = number(strings.TrimSpace(s))
	}
	return r
}
func ensure(b bool) {
	if !b {
		panic("invalid device input")
	}
}
func mapping(m [16]uint16) [16]int64 {
	var out [][16]int64
	var a [16]int64
	for i := range a {
		a[i] = -1
	}
	var search func(uint16)
	search = func(used uint16) {
		if len(out) > 1 {
			return
		}
		i := -1
		for j := range a {
			if a[j] < 0 && (i < 0 || bits.OnesCount16(m[j]&^used) < bits.OnesCount16(m[i]&^used)) {
				i = j
			}
		}
		if i < 0 {
			out = append(out, a)
			return
		}
		for op := int64(0); op < 16; op++ {
			bit := uint16(1) << op
			if m[i]&bit != 0 && used&bit == 0 {
				a[i] = op
				search(used | bit)
				a[i] = -1
			}
		}
	}
	search(0)
	ensure(len(out) == 1)
	return out[0]
}
func day16(s string, part int) int64 {
	var lines []string
	for _, l := range strings.Split(s, "\n") {
		if strings.TrimSpace(l) != "" {
			lines = append(lines, strings.TrimSpace(l))
		}
	}
	var masks [16]uint16
	for i := range masks {
		masks[i] = 65535
	}
	var program []ins
	var count int64
	for i := 0; i < len(lines); {
		if strings.HasPrefix(lines[i], "Before:") {
			ensure(i+2 < len(lines) && !strings.Contains(lines[i+1], ":"))
			ensure(i+2 < len(lines) && strings.HasPrefix(lines[i+2], "After:"))
			before, v, after := nums(lines[i]), nums(lines[i+1]), nums(lines[i+2])
			ensure(len(before) == 4 && len(v) == 4 && len(after) == 4 && v[0] >= 0 && v[0] < 16 && v[3] >= 0 && v[3] < 4)
			var mask uint16
			for op := int64(0); op < 16; op++ {
				r := append([]int64{}, before...)
				if apply(ins{op, v[1], v[2], v[3]}, r) && fmt.Sprint(r) == fmt.Sprint(after) {
					mask |= 1 << op
				}
			}
			if bits.OnesCount16(mask) >= 3 {
				count++
			}
			masks[v[0]] &= mask
			i += 3
		} else {
			ensure(!strings.Contains(lines[i], ":"))
			v := nums(lines[i])
			ensure(len(v) == 4 && v[0] >= 0 && v[0] < 16 && v[3] >= 0 && v[3] < 4)
			program = append(program, ins{v[0], v[1], v[2], v[3]})
			i++
		}
	}
	if part == 1 {
		return count
	}
	table := mapping(masks)
	r := make([]int64, 4)
	for _, v := range program {
		v[0] = table[v[0]]
		ensure(apply(v, r))
	}
	return r[0]
}
func parse(s string) (int, []ins) {
	var lines []string
	for _, l := range strings.Split(s, "\n") {
		if strings.TrimSpace(l) != "" {
			lines = append(lines, l)
		}
	}
	ensure(len(lines) > 0)
	h := strings.Fields(lines[0])
	ensure(len(h) == 2 && h[0] == "#ip")
	ip := int(number(h[1]))
	ensure(ip >= 0 && ip < 6)
	var p []ins
	for _, l := range lines[1:] {
		w := strings.Fields(l)
		ensure(len(w) == 4)
		o := -1
		for i, n := range ops {
			if n == w[0] {
				o = i
			}
		}
		v := ins{int64(o), number(w[1]), number(w[2]), number(w[3])}
		ensure(apply(v, make([]int64, 6)))
		p = append(p, v)
	}
	return ip, p
}
func distinct(v ...int64) bool {
	seen := map[int64]bool{}
	for _, x := range v {
		if x < 0 || x >= 6 || seen[x] {
			return false
		}
		seen[x] = true
	}
	return true
}
func block(p []ins, e []ins) bool {
	if len(p) < len(e) {
		return false
	}
	for i, v := range e {
		got := p[i]
		if got[0] == 9 || got[0] == 8 {
			got[2] = 0
		}
		if got != v {
			return false
		}
	}
	return true
}
func accelerate(p []ins, pc, ip int, r []int64) (int64, bool) {
	k, i := int64(pc), int64(ip)
	if pc+15 <= len(p) {
		x, y, t, n, a := p[pc][3], p[pc+1][3], p[pc+2][3], p[pc+3][2], p[pc+6][3]
		e := []ins{{9, 1, 0, x}, {9, 1, 0, y}, {2, x, y, t}, {15, t, n, t}, {0, t, i, i}, {1, i, 1, i}, {0, x, a, a}, {1, y, 1, y}, {12, y, n, t}, {0, i, t, i}, {9, k + 1, 0, i}, {1, x, 1, x}, {12, x, n, t}, {0, t, i, i}, {9, k, 0, i}}
		if distinct(i, x, y, t, n, a) && block(p[pc:], e) && r[n] > 0 {
			target := r[n]
			for d := int64(1); d <= target/d; d++ {
				if target%d == 0 {
					r[a] = add(r[a], d)
					if d != target/d {
						r[a] = add(r[a], target/d)
					}
				}
			}
			r[x] = add(target, 1)
			r[y] = r[x]
			r[t] = 1
			r[ip] = k + 14
			return k + 15, true
		}
	}
	if pc+11 <= len(p) {
		q, t, n := p[pc][3], p[pc+1][3], p[pc+3][2]
		e := []ins{{9, 0, 0, q}, {1, q, 1, t}, {3, t, 256, t}, {12, t, n, t}, {0, t, i, i}, {1, i, 1, i}, {9, k + 8, 0, i}, {1, q, 1, q}, {9, k, 0, i}, {8, q, 0, n}, {9, p[pc+10][1], 0, i}}
		if distinct(i, q, t, n) && block(p[pc:], e) && r[n] >= 0 && r[n] <= math.MaxInt64-256 {
			r[q] = r[n] / 256
			r[t] = 1
			r[n] = r[q]
			r[ip] = p[pc+10][1]
			return add(r[ip], 1), true
		}
	}
	return 0, false
}
func day19(s string, part int) int64 {
	ip, p := parse(s)
	r := make([]int64, 6)
	r[0] = int64(part - 1)
	for pc := int64(0); pc >= 0 && pc < int64(len(p)); {
		r[ip] = pc
		if next, ok := accelerate(p, int(pc), ip, r); ok {
			pc = next
		} else {
			ensure(apply(p[pc], r))
			pc = add(r[ip], 1)
		}
	}
	return r[0]
}
func day21(s string, part int) int64 {
	ip, p := parse(s)
	ensure(ip != 0)
	watch := -1
	for j, v := range p {
		if v[0] == 15 && (v[1] == 0) != (v[2] == 0) {
			ensure(watch < 0)
			watch = j
		}
	}
	ensure(watch >= 0)
	v := p[watch]
	f, other := v[3], v[1]
	if other == 0 {
		other = v[2]
	}
	i := int64(ip)
	ensure(watch+1 < len(p) && f != 0 && f != i && (p[watch+1] == ins{0, f, i, i} || p[watch+1] == ins{0, i, f, i}))
	exits := map[int64]bool{}
	for exit := int64(watch + 3); exit >= 0 && exit < int64(len(p)); {
		v := p[exit]
		ensure(!exits[exit] && v[0] == 9 && v[3] == i)
		exits[exit] = true
		exit = add(v[1], 1)
	}
	for j, v := range p {
		ensure(v[3] != 0 && (j == watch || !(ra(v[0]) && v[1] == 0 || rb(v[0]) && v[2] == 0)))
	}
	r := make([]int64, 6)
	states := map[[6]int64]bool{}
	values := map[int64]bool{}
	last, has := int64(0), false
	for pc := int64(0); pc >= 0 && pc < int64(len(p)); {
		r[ip] = pc
		if int(pc) == watch {
			key := [6]int64(r)
			if states[key] {
				ensure(has)
				return last
			}
			states[key] = true
			if r[other] >= 0 && !values[r[other]] {
				if !has || part == 2 {
					last = r[other]
				}
				has = true
				values[r[other]] = true
			}
			r[f] = 0
			pc++
		} else if next, ok := accelerate(p, int(pc), ip, r); ok {
			pc = next
		} else {
			ensure(apply(p[pc], r))
			pc = add(r[ip], 1)
		}
	}
	panic("false continuation must reach a repeating checkpoint state")
}
func Solve(s string, day, part int) int64 {
	switch day {
	case 16:
		return day16(s, part)
	case 19:
		return day19(s, part)
	case 21:
		return day21(s, part)
	}
	panic("day")
}
func SelfTest() {
	divisor := "#ip 5\nseti 6 0 4\nseti 1 0 1\nseti 1 0 2\nmulr 1 2 3\neqrr 3 4 3\naddr 3 5 5\naddi 5 1 5\naddr 1 0 0\naddi 2 1 2\ngtrr 2 4 3\naddr 5 3 5\nseti 2 0 5\naddi 1 1 1\ngtrr 1 4 3\naddr 3 5 5\nseti 1 0 5\naddi 0 1000 0\nseti 99 0 5"
	ensure(day19(divisor, 2) == 1013)
	division := "#ip 5\nseti 1000000000000 0 1\nseti 0 0 2\naddi 2 1 3\nmuli 3 256 3\ngtrr 3 1 3\naddr 3 5 5\naddi 5 1 5\nseti 9 0 5\naddi 2 1 2\nseti 1 0 5\nsetr 2 0 1\nseti 11 0 5\neqrr 1 0 3\naddr 3 5 5\nseti 0 0 5"
	ensure(day21(division, 1) == 3906250000 && day21(division, 2) == 0)
	ensure(day16("Before: [3, 2, 1, 1]\n9 2 1 2\nAfter: [3, 2, 2, 1]", 1) == 1)
	var masks [16]uint16
	for i := range masks {
		masks[i] = 1 << i
	}
	masks[1] = 3
	m := mapping(masks)
	for i, v := range m {
		ensure(v == int64(i))
	}
	ensure(day19("#ip 5\naddi 0 7 0\nseti 99 0 5", 2) == 8)
	s := "#ip 5\naddi 1 1 1\nbani 1 3 1\neqrr 1 0 2\naddr 2 5 5\nseti -1 0 5"
	ensure(day21(s, 1) == 1 && day21(s, 2) == 0)
	duplicate := "#ip 5\nseti 0 0 2\nseti 1 0 1\ngtri 2 1 3\naddr 1 3 1\neqrr 1 0 3\naddr 3 5 5\nseti 7 0 5\nseti 99 0 5\naddi 2 1 2\ngtri 2 2 3\naddr 3 5 5\nseti 0 0 5\nseti 0 0 2\nseti 0 0 5"
	ensure(day21(duplicate, 1) == 1 && day21(duplicate, 2) == 2)
}
