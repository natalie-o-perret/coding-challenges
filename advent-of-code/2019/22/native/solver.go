package solver

import (
	"math/big"
	"strings"
)

func number(s string) *big.Int {
	v, ok := new(big.Int).SetString(s, 10)
	if !ok {
		panic("invalid integer")
	}
	return v
}
func mod(v, n *big.Int) *big.Int { return new(big.Int).Mod(v, n) }
func mul(a, b *big.Int) *big.Int { return new(big.Int).Mul(a, b) }
func add(a, b *big.Int) *big.Int { return new(big.Int).Add(a, b) }
func affine(text string, n *big.Int) (*big.Int, *big.Int) {
	if n.Cmp(big.NewInt(1)) <= 0 {
		panic("invalid deck size")
	}
	a, b := big.NewInt(1), big.NewInt(0)
	for _, raw := range strings.Split(strings.ReplaceAll(text, "\r", ""), "\n") {
		if strings.TrimSpace(raw) == "" {
			continue
		}
		var c, d *big.Int
		if raw == "deal into new stack" {
			c, d = big.NewInt(-1), big.NewInt(-1)
		} else if strings.HasPrefix(raw, "cut ") {
			c, d = big.NewInt(1), new(big.Int).Neg(number(raw[4:]))
		} else if strings.HasPrefix(raw, "deal with increment ") {
			c, d = number(raw[20:]), big.NewInt(0)
			if new(big.Int).ModInverse(c, n) == nil {
				panic("increment must permute deck")
			}
		} else {
			panic("unknown shuffle")
		}
		a, b = mod(mul(c, a), n), mod(add(mul(c, b), d), n)
	}
	return a, b
}
func Shuffle(text string, n, count, pos *big.Int, backwards bool) *big.Int {
	if count.Sign() < 0 {
		panic("negative repetitions")
	}
	a, b := affine(text, n)
	c, d, e := big.NewInt(1), big.NewInt(0), new(big.Int).Set(count)
	for e.Sign() > 0 {
		if e.Bit(0) == 1 {
			c, d = mod(mul(a, c), n), mod(add(mul(a, d), b), n)
		}
		a, b = mod(mul(a, a), n), mod(add(mul(a, b), b), n)
		e.Rsh(e, 1)
	}
	if backwards {
		inv := new(big.Int).ModInverse(c, n)
		if inv == nil {
			panic("shuffle is not invertible")
		}
		return mod(mul(new(big.Int).Sub(pos, d), inv), n)
	}
	return mod(add(mul(c, pos), d), n)
}
func Answer(text string, part2 bool) *big.Int {
	if part2 {
		return Shuffle(text, number("119315717514047"), number("101741582076661"), big.NewInt(2020), true)
	}
	return Shuffle(text, big.NewInt(10007), big.NewInt(1), big.NewInt(2019), false)
}
func Checks() {
	s := "deal with increment 7\ndeal into new stack\ndeal into new stack"
	for i, w := range []int64{0, 3, 6, 9, 2, 5, 8, 1, 4, 7} {
		if Shuffle(s, big.NewInt(10), big.NewInt(1), big.NewInt(int64(i)), true).Cmp(big.NewInt(w)) != 0 {
			panic("shuffle check failed")
		}
	}
	if Shuffle("cut -3", big.NewInt(10), big.NewInt(7), big.NewInt(4), false).Int64() != 5 || Shuffle("cut -3", big.NewInt(10), big.NewInt(7), big.NewInt(5), true).Int64() != 4 {
		panic("repeat check failed")
	}
	n := add(new(big.Int).Exp(big.NewInt(10), big.NewInt(80), nil), big.NewInt(7))
	cut := number("123456789012345678901234567890")
	if Shuffle("cut "+cut.String(), n, big.NewInt(11), big.NewInt(42), true).Cmp(mod(add(big.NewInt(42), mul(big.NewInt(11), cut)), n)) != 0 {
		panic("big shuffle check failed")
	}
}
