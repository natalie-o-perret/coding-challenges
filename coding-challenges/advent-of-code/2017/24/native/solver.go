package day24

import (
	"math"
	"strconv"
	"strings"
)

func checkedAdd(a, b int64) int64 {
	if b > math.MaxInt64-a {
		panic("Bridge strength overflow")
	}
	return a + b
}

func Bridges(source string) (int64, int64) {
	components := [][2]int64{}
	for _, line := range strings.Split(strings.TrimSpace(source), "\n") {
		if strings.TrimSpace(line) == "" {
			continue
		}
		parts := strings.Split(strings.TrimSpace(line), "/")
		if len(parts) != 2 {
			panic("Invalid component")
		}
		a, e := strconv.ParseInt(parts[0], 10, 64)
		if e != nil || a < 0 {
			panic("Invalid port")
		}
		b, e := strconv.ParseInt(parts[1], 10, 64)
		if e != nil || b < 0 {
			panic("Invalid port")
		}
		components = append(components, [2]int64{a, b})
	}
	used := make([]bool, len(components))
	var visit func(int64) (int64, int, int64)
	visit = func(port int64) (int64, int, int64) {
		var strongest, longStrength int64
		longest := 0
		for i, pair := range components {
			a, b := pair[0], pair[1]
			if used[i] || (a != port && b != port) {
				continue
			}
			used[i] = true
			next := a
			if a == port {
				next = b
			}
			strength, length, ls := visit(next)
			used[i] = false
			weight := checkedAdd(a, b)
			candidate := checkedAdd(weight, strength)
			longCandidate := checkedAdd(weight, ls)
			if candidate > strongest {
				strongest = candidate
			}
			if length+1 > longest || length+1 == longest && longCandidate > longStrength {
				longest = length + 1
				longStrength = longCandidate
			}
		}
		return strongest, longest, longStrength
	}
	a, _, b := visit(0)
	return a, b
}
