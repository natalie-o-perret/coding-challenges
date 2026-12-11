package solver

import (
	"fmt"
	"math/big"
	"regexp"
	"strconv"
	"strings"
)

func Parse(text string) [][3]int64 {
	var p [][3]int64
	re := regexp.MustCompile(`^<x=(-?\d+), y=(-?\d+), z=(-?\d+)>$`)
	for _, line := range strings.Split(text, "\n") {
		if strings.TrimSpace(line) == "" {
			continue
		}
		m := re.FindStringSubmatch(strings.TrimSpace(line))
		if m == nil {
			panic("Invalid moon")
		}
		var moon [3]int64
		for k := range moon {
			n, err := strconv.ParseInt(m[k+1], 10, 64)
			if err != nil {
				panic(err)
			}
			moon[k] = n
		}
		p = append(p, moon)
	}
	if len(p) == 0 {
		panic("No moons")
	}
	return p
}
func checkedAdd(a, b int64) int64 {
	c := a + b
	if (b > 0 && c < a) || (b < 0 && c > a) {
		panic("Moon arithmetic overflow")
	}
	return c
}
func axisStep(p, v []int64) {
	for a := range p {
		for b := 0; b < a; b++ {
			var d int64
			if p[b] > p[a] {
				d = 1
			} else if p[b] < p[a] {
				d = -1
			}
			v[a] = checkedAdd(v[a], d)
			v[b] = checkedAdd(v[b], -d)
		}
	}
	for a := range p {
		p[a] = checkedAdd(p[a], v[a])
	}
}
func Energy(moons [][3]int64, steps int) *big.Int {
	if steps < 0 {
		panic("Negative steps")
	}
	var p, v [3][]int64
	for k := range p {
		p[k] = make([]int64, len(moons))
		v[k] = make([]int64, len(moons))
		for a := range moons {
			p[k][a] = moons[a][k]
		}
	}
	for t := 0; t < steps; t++ {
		for k := range p {
			axisStep(p[k], v[k])
		}
	}
	total := new(big.Int)
	for a := range moons {
		potential, kinetic := new(big.Int), new(big.Int)
		for k := range p {
			potential.Add(potential, new(big.Int).Abs(big.NewInt(p[k][a])))
			kinetic.Add(kinetic, new(big.Int).Abs(big.NewInt(v[k][a])))
		}
		total.Add(total, new(big.Int).Mul(potential, kinetic))
	}
	return total
}
func Period(moons [][3]int64) *big.Int {
	result := big.NewInt(1)
	for k := 0; k < 3; k++ {
		initial := make([]int64, len(moons))
		for a := range moons {
			initial[a] = moons[a][k]
		}
		p := append([]int64{}, initial...)
		v := make([]int64, len(p))
		var count int64
		for {
			axisStep(p, v)
			count = checkedAdd(count, 1)
			done := true
			for a := range p {
				if p[a] != initial[a] || v[a] != 0 {
					done = false
					break
				}
			}
			if done {
				break
			}
		}
		n := big.NewInt(count)
		g := new(big.Int).GCD(nil, nil, result, n)
		result.Mul(result.Div(result, g), n)
	}
	return result
}
func Solve(text string, part int) string {
	p := Parse(text)
	if part == 1 {
		return fmt.Sprint(Energy(p, 1000))
	}
	return Period(p).String()
}
func SelfTest() {
	p := Parse("<x=-1, y=0, z=2>\n<x=2, y=-10, z=-7>\n<x=4, y=-8, z=8>\n<x=3, y=5, z=-1>")
	if Energy(p, 10).String() != "179" || Period(p).String() != "2772" || Period([][3]int64{{0, 0, 0}}).String() != "1" {
		panic("Moon assertion failed")
	}
}
