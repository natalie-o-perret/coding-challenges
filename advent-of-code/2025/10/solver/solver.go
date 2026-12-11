package solver

import (
	"strconv"
	"strings"
)

const sample = "[.##.] (3) (1,3) (2) (2,3) (0,2) (0,1) {3,5,4,7}\n[...#.] (0,2,3,4) (2,3) (0,4) (0,1,2) (1,2,3,4) {7,5,12,7,2}\n[.###.#] (0,1,2,3,4) (0,3,4) (0,1,2,4,5) (1,2) {10,11,11,5,10,5}"

type machine struct {
	lights  []int64
	buttons [][]int64
	target  []int64
}
type subset struct {
	state []int64
	cost  int64
}

func numbers(token string, left, right byte) []int64 {
	if len(token) < 3 || token[0] != left || token[len(token)-1] != right {
		panic("invalid brackets")
	}
	var values []int64
	for _, s := range strings.Split(token[1:len(token)-1], ",") {
		if s == "" {
			panic("missing number")
		}
		for _, c := range s {
			if c < '0' || c > '9' {
				panic("invalid number")
			}
		}
		v, err := strconv.ParseInt(s, 10, 64)
		if err != nil {
			panic(err)
		}
		values = append(values, v)
	}
	return values
}
func parse(line string) machine {
	tokens := strings.Fields(line)
	if len(tokens) < 3 || len(tokens) > 22 {
		panic("expected 1..20 buttons")
	}
	d := tokens[0]
	if len(d) < 3 || len(d) > 62 || d[0] != '[' || d[len(d)-1] != ']' {
		panic("invalid diagram")
	}
	lights := make([]int64, len(d)-2)
	for i, c := range d[1 : len(d)-1] {
		if c == '#' {
			lights[i] = 1
		} else if c != '.' {
			panic("invalid light")
		}
	}
	var buttons [][]int64
	for _, token := range tokens[1 : len(tokens)-1] {
		button := make([]int64, len(lights))
		for _, i := range numbers(token, '(', ')') {
			if i >= int64(len(lights)) || button[i] != 0 {
				panic("invalid button index")
			}
			button[i] = 1
		}
		buttons = append(buttons, button)
	}
	target := numbers(tokens[len(tokens)-1], '{', '}')
	if len(target) != len(lights) {
		panic("joltage dimensions")
	}
	for _, v := range target {
		if v > 1000000000 {
			panic("joltage bound")
		}
	}
	return machine{lights, buttons, target}
}
func key(state []int64, parity bool) string {
	values := make([]string, len(state))
	for i, v := range state {
		if parity {
			v %= 2
		}
		values[i] = strconv.FormatInt(v, 10)
	}
	return strings.Join(values, ",")
}
func minimum(m machine, joltage bool) int64 {
	// shortcut: subsets are exponential in buttons, use another exact search above 20.
	zero := make([]int64, len(m.lights))
	states := map[string]subset{key(zero, false): {zero, 0}}
	for _, button := range m.buttons {
		old := make([]subset, 0, len(states))
		for _, s := range states {
			old = append(old, s)
		}
		for _, s := range old {
			next := make([]int64, len(s.state))
			for i, v := range s.state {
				next[i] = v + button[i]
			}
			k := key(next, false)
			prior, ok := states[k]
			if !ok || s.cost+1 < prior.cost {
				states[k] = subset{next, s.cost + 1}
			}
		}
	}
	groups := map[string][]subset{}
	for _, s := range states {
		k := key(s.state, true)
		groups[k] = append(groups[k], s)
	}
	if !joltage {
		best := int64(-1)
		for _, s := range groups[key(m.lights, false)] {
			if best < 0 || s.cost < best {
				best = s.cost
			}
		}
		return best
	}
	memo := map[string]int64{}
	var search func([]int64) int64
	search = func(target []int64) int64 {
		allZero := true
		for _, v := range target {
			if v != 0 {
				allZero = false
				break
			}
		}
		if allZero {
			return 0
		}
		k := key(target, false)
		if cached, ok := memo[k]; ok {
			return cached
		}
		best := int64(-1)
		for _, s := range groups[key(target, true)] {
			next := make([]int64, len(target))
			feasible := true
			for i, t := range target {
				if s.state[i] > t {
					feasible = false
					break
				}
				next[i] = (t - s.state[i]) / 2
			}
			if !feasible {
				continue
			}
			rest := search(next)
			if rest < 0 {
				continue
			}
			candidate := s.cost + 2*rest
			if best < 0 || candidate < best {
				best = candidate
			}
		}
		memo[k] = best
		return best
	}
	return search(m.target)
}
func Solve(source string, joltage bool) int64 {
	lines := strings.Split(strings.TrimSpace(source), "\n")
	if len(lines) > 10000 {
		panic("machine count bound")
	}
	var total int64
	for _, line := range lines {
		result := minimum(parse(line), joltage)
		if result < 0 {
			panic("infeasible machine")
		}
		total += result
	}
	return total
}
func SelfTest() {
	if Solve(sample, false) != 7 || Solve(sample, true) != 33 || Solve("[##] (0) (1) (0,1) {1000000000,1000000000}", true) != 1000000000 || Solve("[.] (0) (0) {0}", true) != 0 || minimum(parse("[##] (0,1) {1,2}"), true) != -1 || minimum(parse("[.#] (0) {0,0}"), false) != -1 || Solve("[#] (0) (0) (0) {7}", true) != 7 {
		panic("button assertion failed")
	}
}
