package claw

import (
	"math/big"
	"regexp"
	"strings"
)

var pattern = regexp.MustCompile(`^Button A: X\+(\d+), Y\+(\d+)\s+Button B: X\+(\d+), Y\+(\d+)\s+Prize: X=(\d+), Y=(\d+)$`)

func add(a, b *big.Int) *big.Int { return new(big.Int).Add(a, b) }
func sub(a, b *big.Int) *big.Int { return new(big.Int).Sub(a, b) }
func mul(a, b *big.Int) *big.Int { return new(big.Int).Mul(a, b) }
func div(a, b *big.Int) *big.Int { return new(big.Int).Div(a, b) }
func rem(a, b *big.Int) *big.Int { return new(big.Int).Rem(a, b) }
func neg(a *big.Int) *big.Int    { return new(big.Int).Neg(a) }
func Cost(v [6]*big.Int, limit *big.Int) *big.Int {
	ax, ay, bx, by, px, py := v[0], v[1], v[2], v[3], v[4], v[5]
	zero := new(big.Int)
	three := big.NewInt(3)
	valid := func(a, b *big.Int) bool {
		return a.Sign() >= 0 && b.Sign() >= 0 && (limit == nil || a.Cmp(limit) <= 0 && b.Cmp(limit) <= 0)
	}
	det := sub(mul(ax, by), mul(ay, bx))
	if det.Sign() != 0 {
		na, nb := sub(mul(px, by), mul(py, bx)), sub(mul(ax, py), mul(ay, px))
		if rem(na, det).Sign() != 0 || rem(nb, det).Sign() != 0 {
			return zero
		}
		a, b := new(big.Int).Quo(na, det), new(big.Int).Quo(nb, det)
		if valid(a, b) {
			return add(mul(three, a), b)
		}
		return zero
	}
	if mul(ax, py).Cmp(mul(ay, px)) != 0 || mul(bx, py).Cmp(mul(by, px)) != 0 {
		return zero
	}
	u, w, t := ax, bx, px
	if u.Sign() == 0 && w.Sign() == 0 {
		u, w, t = ay, by, py
	}
	if u.Sign() == 0 && w.Sign() == 0 {
		return zero
	}
	if u.Sign() == 0 {
		b := div(t, w)
		if rem(t, w).Sign() == 0 && valid(zero, b) {
			return b
		}
		return zero
	}
	if w.Sign() == 0 {
		a := div(t, u)
		if rem(t, u).Sign() == 0 && valid(a, zero) {
			return mul(three, a)
		}
		return zero
	}
	x, y := new(big.Int), new(big.Int)
	g := new(big.Int).GCD(x, y, u, w)
	if rem(t, g).Sign() != 0 {
		return zero
	}
	a, b, da, db := mul(x, div(t, g)), mul(y, div(t, g)), div(w, g), div(u, g)
	lo, hi := neg(div(a, da)), div(b, db)
	if limit != nil {
		l, h := neg(div(sub(limit, b), db)), div(sub(limit, a), da)
		if l.Cmp(lo) > 0 {
			lo = l
		}
		if h.Cmp(hi) < 0 {
			hi = h
		}
	}
	if lo.Cmp(hi) > 0 {
		return zero
	}
	k := lo
	if mul(three, da).Cmp(db) < 0 {
		k = hi
	}
	return add(mul(three, add(a, mul(k, da))), sub(b, mul(k, db)))
}
func Solve(source string, shifted bool) *big.Int {
	total := new(big.Int)
	for _, block := range strings.Split(strings.TrimSpace(strings.ReplaceAll(source, "\r\n", "\n")), "\n\n") {
		m := pattern.FindStringSubmatch(block)
		if m == nil {
			panic("Invalid claw machine")
		}
		var v [6]*big.Int
		for i := range v {
			v[i], _ = new(big.Int).SetString(m[i+1], 10)
		}
		limit := big.NewInt(100)
		if shifted {
			v[4].Add(v[4], big.NewInt(10000000000000))
			v[5].Add(v[5], big.NewInt(10000000000000))
			limit = nil
		}
		total.Add(total, Cost(v, limit))
	}
	return total
}
