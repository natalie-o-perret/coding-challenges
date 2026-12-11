package day20

import (
	"math/big"
	"regexp"
	"sort"
	"strings"
)

func parse(source string) [][9]*big.Int {
	pattern := regexp.MustCompile(`^p=<\s*(-?\d+)\s*,\s*(-?\d+)\s*,\s*(-?\d+)\s*>,\s*v=<\s*(-?\d+)\s*,\s*(-?\d+)\s*,\s*(-?\d+)\s*>,\s*a=<\s*(-?\d+)\s*,\s*(-?\d+)\s*,\s*(-?\d+)\s*>$`)
	particles := [][9]*big.Int{}
	for _, line := range strings.Split(strings.TrimSpace(source), "\n") {
		fields := pattern.FindStringSubmatch(strings.TrimSpace(line))
		if fields == nil {
			panic("Invalid particle")
		}
		var particle [9]*big.Int
		for i := range particle {
			value, ok := new(big.Int).SetString(fields[i+1], 10)
			if !ok {
				panic("Invalid coordinate")
			}
			particle[i] = value
		}
		particles = append(particles, particle)
	}
	if len(particles) == 0 {
		panic("No particles")
	}
	return particles
}

func key(p [9]*big.Int) [3]*big.Int {
	result := [3]*big.Int{new(big.Int), new(big.Int), new(big.Int)}
	for axis := 0; axis < 3; axis++ {
		x, v, a := p[axis], p[axis+3], p[axis+6]
		sign := a.Sign()
		if sign == 0 {
			sign = v.Sign()
		}
		if sign == 0 {
			sign = x.Sign()
		}
		coefficients := [3]*big.Int{
			new(big.Int).Set(a),
			new(big.Int).Add(a, new(big.Int).Lsh(v, 1)),
			new(big.Int).Lsh(x, 1),
		}
		for i, coefficient := range coefficients {
			result[i].Add(result[i], coefficient.Mul(coefficient, big.NewInt(int64(sign))))
		}
	}
	return result
}

func less(a, b [3]*big.Int) bool {
	for i := range a {
		if comparison := a[i].Cmp(b[i]); comparison != 0 {
			return comparison < 0
		}
	}
	return false
}

func Closest(source string) int {
	particles := parse(source)
	best := 0
	bestKey := key(particles[0])
	for i, p := range particles[1:] {
		candidate := key(p)
		if less(candidate, bestKey) {
			best, bestKey = i+1, candidate
		}
	}
	return best
}

func roots(a, b, c *big.Int) []*big.Int {
	result := make([]*big.Int, 0, 2)
	addRoot := func(numerator, denominator *big.Int) {
		quotient, remainder := new(big.Int), new(big.Int)
		quotient.QuoRem(numerator, denominator, remainder)
		if remainder.Sign() == 0 && quotient.Sign() >= 0 {
			if len(result) == 0 || result[0].Cmp(quotient) != 0 {
				result = append(result, quotient)
			}
		}
	}
	if a.Sign() == 0 {
		if b.Sign() == 0 {
			if c.Sign() == 0 {
				return nil
			}
			return result
		}
		addRoot(new(big.Int).Neg(c), b)
		return result
	}
	discriminant := new(big.Int).Sub(new(big.Int).Mul(b, b), new(big.Int).Lsh(new(big.Int).Mul(a, c), 2))
	if discriminant.Sign() < 0 {
		return result
	}
	root := new(big.Int).Sqrt(discriminant)
	if new(big.Int).Mul(root, root).Cmp(discriminant) != 0 {
		return result
	}
	denominator := new(big.Int).Lsh(a, 1)
	addRoot(new(big.Int).Sub(new(big.Int).Neg(b), root), denominator)
	addRoot(new(big.Int).Add(new(big.Int).Neg(b), root), denominator)
	return result
}

func Survivors(source string) int {
	particles := parse(source)
	events := map[string][][2]int{}
	eventTimes := map[string]*big.Int{}
	for i, left := range particles {
		for j, right := range particles[:i] {
			var times []*big.Int
			for axis := 0; axis < 3; axis++ {
				p := new(big.Int).Sub(left[axis], right[axis])
				v := new(big.Int).Sub(left[axis+3], right[axis+3])
				a := new(big.Int).Sub(left[axis+6], right[axis+6])
				candidates := roots(a, new(big.Int).Add(a, new(big.Int).Lsh(v, 1)), new(big.Int).Lsh(p, 1))
				if candidates == nil {
					continue
				}
				if times == nil {
					times = candidates
					continue
				}
				intersection := make([]*big.Int, 0, 2)
				for _, t := range times {
					for _, other := range candidates {
						if t.Cmp(other) == 0 {
							intersection = append(intersection, t)
						}
					}
				}
				times = intersection
			}
			if times == nil {
				times = []*big.Int{new(big.Int)}
			}
			for _, t := range times {
				text := t.String()
				events[text] = append(events[text], [2]int{i, j})
				eventTimes[text] = t
			}
		}
	}
	times := []*big.Int{}
	for _, t := range eventTimes {
		times = append(times, t)
	}
	sort.Slice(times, func(i, j int) bool { return times[i].Cmp(times[j]) < 0 })
	alive := make([]bool, len(particles))
	for i := range alive {
		alive[i] = true
	}
	for _, t := range times {
		removed := map[int]bool{}
		for _, pair := range events[t.String()] {
			if alive[pair[0]] && alive[pair[1]] {
				removed[pair[0]], removed[pair[1]] = true, true
			}
		}
		for i := range removed {
			alive[i] = false
		}
	}
	answer := 0
	for _, value := range alive {
		if value {
			answer++
		}
	}
	return answer
}
