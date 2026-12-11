package solver

import (
	"math/big"
	"strings"
)

func Solve(source string, part int) string {
	x, y := big.NewInt(0), big.NewInt(0)
	dx, dy := big.NewInt(1), big.NewInt(0)
	if part == 2 {
		dx.SetInt64(10)
		dy.SetInt64(1)
	}
	for _, s := range strings.Split(strings.TrimSpace(source), "\n") {
		s = strings.TrimSuffix(s, "\r")
		if len(s) < 2 {
			panic("Invalid instruction")
		}
		for _, c := range s[1:] {
			if c < '0' || c > '9' {
				panic("Invalid magnitude")
			}
		}
		n, ok := new(big.Int).SetString(s[1:], 10)
		if !ok {
			panic("Invalid magnitude")
		}
		switch s[0] {
		case 'L', 'R':
			q, r := new(big.Int), new(big.Int)
			q.QuoRem(n, big.NewInt(90), r)
			if r.Sign() != 0 {
				panic("Invalid rotation")
			}
			if s[0] == 'R' {
				q.Neg(q)
			}
			turns := new(big.Int).Mod(q, big.NewInt(4)).Int64()
			for i := int64(0); i < turns; i++ {
				dx, dy = new(big.Int).Neg(dy), dx
			}
		case 'F':
			x.Add(x, new(big.Int).Mul(n, dx))
			y.Add(y, new(big.Int).Mul(n, dy))
		case 'N', 'S', 'E', 'W':
			a, b := x, y
			if part == 2 {
				a, b = dx, dy
			}
			if s[0] == 'S' || s[0] == 'W' {
				n.Neg(n)
			}
			if s[0] == 'E' || s[0] == 'W' {
				a.Add(a, n)
			} else {
				b.Add(b, n)
			}
		default:
			panic("Invalid operation")
		}
	}
	return new(big.Int).Add(new(big.Int).Abs(x), new(big.Int).Abs(y)).String()
}
func Check() {
	s := "F10\nN3\nF7\nR90\nF11"
	if Solve(s, 1) != "25" || Solve(s, 2) != "286" || Solve("L450\nF2", 1) != "2" {
		panic("Assertion failed")
	}
}
