package day25

import (
	"math/big"
	"strings"
)

func Solve(s string, p int) string {
	total := big.NewInt(0)
	five := big.NewInt(5)
	for _, line := range strings.Fields(s) {
		n := big.NewInt(0)
		for _, c := range line {
			v, ok := map[rune]int64{'2': 2, '1': 1, '0': 0, '-': -1, '=': -2}[c]
			if !ok {
				panic("SNAFU digit")
			}
			n.Mul(n, five)
			n.Add(n, big.NewInt(v))
		}
		total.Add(total, n)
	}
	out := []byte{}
	for total.Sign() != 0 {
		shifted := new(big.Int).Add(total, big.NewInt(2))
		remainder := new(big.Int)
		total.DivMod(shifted, five, remainder)
		out = append(out, "=-012"[remainder.Int64()])
	}
	if len(out) == 0 {
		return "0"
	}
	for i, j := 0, len(out)-1; i < j; i, j = i+1, j-1 {
		out[i], out[j] = out[j], out[i]
	}
	return string(out)
}
