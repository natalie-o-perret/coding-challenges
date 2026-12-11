package day24

import (
	"fmt"
	"math/big"
	"sort"
	"strconv"
	"strings"
)

type Gate struct{ A, Op, B, Out string }

func Parse(source string) (map[string]int, []Gate) {
	sections := strings.Split(strings.TrimSpace(strings.ReplaceAll(source, "\r", "")), "\n\n")
	if len(sections) != 2 {
		panic("expected inputs and gates")
	}
	values := map[string]int{}
	names := map[string]bool{}
	for _, line := range strings.Split(sections[0], "\n") {
		f := strings.Split(line, ": ")
		if len(f) != 2 || (f[1] != "0" && f[1] != "1") || names[f[0]] {
			panic("invalid input bit")
		}
		values[f[0]], names[f[0]] = int(f[1][0]-'0'), true
	}
	gates := []Gate{}
	for _, line := range strings.Split(sections[1], "\n") {
		f := strings.Fields(line)
		if len(f) != 5 || f[3] != "->" || (f[1] != "AND" && f[1] != "OR" && f[1] != "XOR") || names[f[4]] {
			panic("invalid gate")
		}
		names[f[4]] = true
		gates = append(gates, Gate{f[0], f[1], f[2], f[4]})
	}
	for _, g := range gates {
		if !names[g.A] || !names[g.B] {
			panic("undefined wire")
		}
	}
	return values, gates
}

func Evaluate(initial map[string]int, gates []Gate) string {
	values := map[string]int{}
	for k, v := range initial {
		values[k] = v
	}
	pending := append([]Gate{}, gates...)
	for len(pending) > 0 {
		rest := []Gate{}
		for _, g := range pending {
			a, okA := values[g.A]
			b, okB := values[g.B]
			if !okA || !okB {
				rest = append(rest, g)
				continue
			}
			switch g.Op {
			case "AND":
				values[g.Out] = a & b
			case "OR":
				values[g.Out] = a | b
			case "XOR":
				values[g.Out] = a ^ b
			default:
				panic("invalid operator")
			}
		}
		if len(rest) == len(pending) {
			panic("cyclic circuit")
		}
		pending = rest
	}
	answer := new(big.Int)
	bits := map[int]bool{}
	for name, value := range values {
		if !strings.HasPrefix(name, "z") {
			continue
		}
		bit, err := strconv.Atoi(name[1:])
		if err != nil || bit < 0 || bits[bit] {
			panic("invalid output bit")
		}
		bits[bit] = true
		answer.SetBit(answer, bit, uint(value))
	}
	for i := 0; i < len(bits); i++ {
		if !bits[i] {
			panic("non-contiguous output")
		}
	}
	return answer.String()
}

func Repair(values map[string]int, gates []Gate, pairCount int) string {
	xs, ys := []string{}, []string{}
	for k := range values {
		if strings.HasPrefix(k, "x") {
			xs = append(xs, k)
		}
		if strings.HasPrefix(k, "y") {
			ys = append(ys, k)
		}
	}
	sort.Strings(xs)
	sort.Strings(ys)
	if len(xs) == 0 || len(xs) != len(ys) {
		panic("missing adder inputs")
	}
	wire := func(p string, i int) string { return fmt.Sprintf("%s%0*d", p, len(xs[0])-1, i) }
	n := len(xs)
	for i := 0; i < n; i++ {
		if xs[i] != wire("x", i) || ys[i] != wire("y", i) {
			panic("non-contiguous inputs")
		}
	}
	key := func(op, a, b string) [3]string {
		if a > b {
			a, b = b, a
		}
		return [3]string{op, a, b}
	}
	index := map[[3]string]int{}
	for i, g := range gates {
		k := key(g.Op, g.A, g.B)
		if _, ok := index[k]; ok {
			panic("duplicate expression")
		}
		index[k] = i
	}
	find := func(op, a, b string) int {
		if i, ok := index[key(op, a, b)]; ok {
			return i
		}
		return -1
	}
	basic := make([][2]int, n)
	for i := range basic {
		basic[i] = [2]int{find("XOR", xs[i], ys[i]), find("AND", xs[i], ys[i])}
		if basic[i][0] < 0 || basic[i][1] < 0 {
			panic("missing input gate")
		}
	}
	original := make([]string, len(gates))
	names := map[string]bool{}
	for i, g := range gates {
		original[i] = g.Out
		names[g.Out] = true
	}
	for i := 0; i <= n; i++ {
		if !names[wire("z", i)] {
			panic("missing output")
		}
	}
	zCount := 0
	for name := range names {
		if strings.HasPrefix(name, "z") {
			zCount++
		}
	}
	if zCount != n+1 {
		panic("extra adder output")
	}
	type requirement struct {
		producer int
		target   string
	}
	type alternative struct {
		op     string
		a, b   int
		paired bool
	}
	type pair [2]string
	seen := map[string]bool{}
	var search func([]string, map[string]bool, []pair) ([]pair, bool)
	search = func(outputs []string, used map[string]bool, swaps []pair) ([]pair, bool) {
		usedNames := []string{}
		for name := range used {
			usedNames = append(usedNames, name)
		}
		sort.Strings(usedNames)
		state := strings.Join(outputs, "|") + ":" + strings.Join(usedNames, "|")
		if seen[state] {
			return nil, false
		}
		seen[state] = true
		producers := map[string]int{}
		for i, out := range outputs {
			producers[out] = i
		}
		apply := func(reqs []requirement) ([]pair, bool) {
			trial := append([]string{}, outputs...)
			touched := map[string]bool{}
			for k, v := range used {
				touched[k] = v
			}
			pairs := append([]pair{}, swaps...)
			changed := false
			for _, r := range reqs {
				current := trial[r.producer]
				if current == r.target {
					continue
				}
				if _, ok := producers[r.target]; !ok || touched[current] || touched[r.target] {
					return nil, false
				}
				other := -1
				for i, name := range trial {
					if name == r.target {
						other = i
						break
					}
				}
				trial[r.producer], trial[other] = r.target, current
				touched[current], touched[r.target], changed = true, true, true
				pairs = append(pairs, pair{current, r.target})
				if len(pairs) > pairCount {
					return nil, false
				}
			}
			if !changed {
				return nil, false
			}
			return search(trial, touched, pairs)
		}
		alternatives := []alternative{}
		backtrack := func(reqs []requirement) ([]pair, bool) {
			if len(reqs) > 0 {
				if result, ok := apply(reqs); ok {
					return result, true
				}
			}
			for j := len(alternatives) - 1; j >= 0; j-- {
				c := alternatives[j]
				for _, g := range gates {
					_, hasA := producers[g.A]
					_, hasB := producers[g.B]
					if g.Op != c.op || !hasA || !hasB || (c.paired && find("AND", g.A, g.B) < 0) {
						continue
					}
					for _, inputs := range []pair{{g.A, g.B}, {g.B, g.A}} {
						if result, ok := apply([]requirement{{c.a, inputs[0]}, {c.b, inputs[1]}}); ok {
							return result, true
						}
					}
				}
			}
			return nil, false
		}
		p0, carry := basic[0][0], basic[0][1]
		if outputs[p0] != wire("z", 0) {
			return apply([]requirement{{p0, wire("z", 0)}})
		}
		for bit := 1; bit < n; bit++ {
			p, g := basic[bit][0], basic[bit][1]
			alternatives = append(alternatives, alternative{"XOR", p, carry, true})
			s, h := find("XOR", outputs[p], outputs[carry]), find("AND", outputs[p], outputs[carry])
			if s < 0 || h < 0 {
				return backtrack(nil)
			}
			if outputs[s] != wire("z", bit) {
				return backtrack([]requirement{{s, wire("z", bit)}})
			}
			alternatives = append(alternatives, alternative{"OR", g, h, false})
			next := find("OR", outputs[g], outputs[h])
			if next < 0 {
				return backtrack(nil)
			}
			carry = next
		}
		if outputs[carry] != wire("z", n) {
			return backtrack([]requirement{{carry, wire("z", n)}})
		}
		// All sum and carry recurrences match, proving the adder for every input.
		if len(swaps) == pairCount {
			return swaps, true
		}
		return backtrack(nil)
	}
	solution, ok := search(original, map[string]bool{}, nil)
	if !ok {
		panic("no disjoint ripple-adder repair")
	}
	answer := []string{}
	for _, p := range solution {
		answer = append(answer, p[0], p[1])
	}
	sort.Strings(answer)
	return strings.Join(answer, ",")
}

func SelfTest() {
	values := map[string]int{}
	for i := 0; i < 4; i++ {
		values[fmt.Sprintf("x%02d", i)] = (5 >> i) & 1
		values[fmt.Sprintf("y%02d", i)] = (6 >> i) & 1
	}
	gates := []Gate{{"x00", "XOR", "y00", "z00"}, {"x00", "AND", "y00", "c01"}}
	for i := 1; i < 4; i++ {
		x, y, p, g, h, c := fmt.Sprintf("x%02d", i), fmt.Sprintf("y%02d", i), fmt.Sprintf("p%02d", i), fmt.Sprintf("g%02d", i), fmt.Sprintf("h%02d", i), fmt.Sprintf("c%02d", i)
		next := fmt.Sprintf("c%02d", i+1)
		if i == 3 {
			next = "z04"
		}
		gates = append(gates, Gate{x, "XOR", y, p}, Gate{x, "AND", y, g}, Gate{p, "XOR", c, fmt.Sprintf("z%02d", i)}, Gate{p, "AND", c, h}, Gate{g, "OR", h, next})
	}
	if Evaluate(values, gates) != "11" || Repair(values, gates, 0) != "" {
		panic("adder test")
	}
	swaps := map[string]string{}
	for _, p := range [][2]string{{"z00", "z01"}, {"z02", "z03"}, {"p01", "g01"}, {"p02", "g02"}} {
		swaps[p[0]] = p[1]
		swaps[p[1]] = p[0]
	}
	broken := append([]Gate{}, gates...)
	for i, g := range broken {
		if out, ok := swaps[g.Out]; ok {
			broken[i].Out = out
		}
	}
	if Repair(values, broken, 4) != "g01,g02,p01,p02,z00,z01,z02,z03" {
		panic("repair test")
	}
	for x := 0; x < 16; x++ {
		for y := 0; y < 16; y++ {
			for i := 0; i < 4; i++ {
				values[fmt.Sprintf("x%02d", i)] = (x >> i) & 1
				values[fmt.Sprintf("y%02d", i)] = (y >> i) & 1
			}
			if Evaluate(values, gates) != strconv.Itoa(x+y) {
				panic("whole-adder test")
			}
		}
	}
}
