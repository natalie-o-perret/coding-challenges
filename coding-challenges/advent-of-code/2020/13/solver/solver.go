package solver

import (
	"math/big"
	"strings"
)

func natural(s string) *big.Int {
	if s == "" {
		panic("Empty integer")
	}
	for _, c := range s {
		if c < '0' || c > '9' {
			panic("Invalid integer")
		}
	}
	n, ok := new(big.Int).SetString(s, 10)
	if !ok {
		panic("Invalid integer")
	}
	return n
}
func Solve(source string, part int) string {
	lines := strings.Split(strings.ReplaceAll(strings.TrimSpace(source), "\r\n", "\n"), "\n")
	if len(lines) != 2 {
		panic("Invalid schedule")
	}
	time := natural(lines[0])
	t, period := big.NewInt(0), big.NewInt(1)
	var bestWait, bestBus *big.Int
	count := 0
	for offset, s := range strings.Split(lines[1], ",") {
		if s == "x" {
			continue
		}
		bus := natural(s)
		if bus.Sign() <= 0 {
			panic("Invalid period")
		}
		count++
		wait := new(big.Int).Mod(new(big.Int).Neg(time), bus)
		if bestWait == nil || wait.Cmp(bestWait) < 0 || wait.Cmp(bestWait) == 0 && bus.Cmp(bestBus) < 0 {
			bestWait, bestBus = wait, bus
		}
		if part == 1 {
			continue
		}
		g := new(big.Int).GCD(nil, nil, period, bus)
		delta := new(big.Int).Sub(big.NewInt(-int64(offset)), t)
		if new(big.Int).Mod(delta, g).Sign() != 0 {
			panic("Inconsistent schedule")
		}
		modulus := new(big.Int).Quo(bus, g)
		step := big.NewInt(0)
		if modulus.Cmp(big.NewInt(1)) != 0 {
			inverse := new(big.Int).ModInverse(new(big.Int).Quo(period, g), modulus)
			if inverse == nil {
				panic("No modular inverse")
			}
			step.Mod(new(big.Int).Mul(new(big.Int).Quo(delta, g), inverse), modulus)
		}
		t.Add(t, new(big.Int).Mul(period, step))
		period.Mul(period, modulus)
		t.Mod(t, period)
	}
	if count == 0 {
		panic("No buses")
	}
	if part == 1 {
		return new(big.Int).Mul(bestWait, bestBus).String()
	}
	return t.String()
}
func Check() {
	s := "939\n7,13,x,x,59,x,31,19"
	if Solve(s, 1) != "295" || Solve(s, 2) != "1068781" || Solve("0\n6,x,8", 2) != "6" || Solve("10\n5,7", 1) != "0" {
		panic("Assertion failed")
	}
}
