package solver

import (
	"sort"
	"strconv"
	"strings"
)

func Parse(text string) (map[int64]bool, map[int]bool) {
	lines := strings.Split(strings.TrimSpace(text), "\n")
	if !strings.HasPrefix(lines[0], "initial state: ") {
		panic("Missing initial state")
	}
	initial := strings.TrimPrefix(lines[0], "initial state: ")
	if initial == "" {
		panic("Empty initial state")
	}
	state := map[int64]bool{}
	for i, c := range initial {
		if c == '#' {
			state[int64(i)] = true
		} else if c != '.' {
			panic("Invalid initial state")
		}
	}
	rules, seen := map[int]bool{}, map[int]bool{}
	for _, line := range lines[1:] {
		line = strings.TrimSpace(line)
		if line == "" {
			continue
		}
		if len(line) != 10 || line[5:9] != " => " {
			panic("Invalid rule")
		}
		mask := 0
		for _, c := range line[:5] {
			mask *= 2
			if c == '#' {
				mask++
			} else if c != '.' {
				panic("Invalid rule")
			}
		}
		if seen[mask] {
			panic("Duplicate rule")
		}
		seen[mask] = true
		if line[9] == '#' {
			rules[mask] = true
		} else if line[9] != '.' {
			panic("Invalid rule")
		}
	}
	if rules[0] {
		panic("Infinite plant background")
	}
	return state, rules
}

type occurrence struct{ generation, origin int64 }

func Grow(initial map[int64]bool, rules map[int]bool, target int64) int64 {
	state := map[int64]bool{}
	for x := range initial {
		state[x] = true
	}
	seen := map[string]occurrence{}
	generation := int64(0)
	for generation < target && len(state) > 0 {
		xs := []int64{}
		for x := range state {
			xs = append(xs, x)
		}
		sort.Slice(xs, func(i, j int) bool { return xs[i] < xs[j] })
		origin := xs[0]
		var key strings.Builder
		for _, x := range xs {
			key.WriteString(strconv.FormatInt(x-origin, 10))
			key.WriteByte(',')
		}
		shape := key.String()
		if old, ok := seen[shape]; ok {
			count := (target - generation) / (generation - old.generation)
			if count > 0 {
				next := map[int64]bool{}
				for x := range state {
					next[x+count*(origin-old.origin)] = true
				}
				state = next
				generation += count * (generation - old.generation)
				seen = map[string]occurrence{}
				continue
			}
		}
		seen[shape] = occurrence{generation, origin}
		next := map[int64]bool{}
		for i := origin - 2; i <= xs[len(xs)-1]+2; i++ {
			mask := 0
			for d := int64(-2); d <= 2; d++ {
				mask *= 2
				if state[i+d] {
					mask++
				}
			}
			if rules[mask] {
				next[i] = true
			}
		}
		state = next
		generation++
	}
	sum := int64(0)
	for x := range state {
		sum += x
	}
	return sum
}
func Checks() {
	if Grow(map[int64]bool{0: true}, map[int]bool{2: true, 4: true, 6: true}, 20) != -10 || Grow(map[int64]bool{0: true}, map[int]bool{2: true, 4: true, 6: true}, 50000000000) != -25000000000 {
		panic("Period two assertion")
	}
	if Grow(map[int64]bool{0: true}, map[int]bool{8: true}, 50000000000) != 50000000000 || Grow(map[int64]bool{0: true}, map[int]bool{2: true}, 50000000000) != -50000000000 || Grow(map[int64]bool{0: true}, map[int]bool{}, 20) != 0 {
		panic("Cycle assertion")
	}
}
