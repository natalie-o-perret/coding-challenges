package pebbles

import (
	"math/big"
	"strings"
)

type key struct {
	v string
	n int
}

func Solve(source string, steps int) *big.Int {
	memo := map[key]*big.Int{}
	var stones func(string, int) *big.Int
	stones = func(text string, n int) *big.Int {
		v, ok := new(big.Int).SetString(text, 10)
		if !ok || v.Sign() < 0 {
			panic("Invalid stone")
		}
		text = v.String()
		if n == 0 {
			return big.NewInt(1)
		}
		k := key{text, n}
		if a, ok := memo[k]; ok {
			return a
		}
		var answer *big.Int
		if v.Sign() == 0 {
			answer = stones("1", n-1)
		} else if len(text)%2 == 0 {
			h := len(text) / 2
			answer = new(big.Int).Add(stones(text[:h], n-1), stones(text[h:], n-1))
		} else {
			answer = stones(new(big.Int).Mul(v, big.NewInt(2024)).String(), n-1)
		}
		memo[k] = answer
		return answer
	}
	fields := strings.Fields(source)
	if len(fields) == 0 {
		panic("Empty stones")
	}
	total := new(big.Int)
	for _, f := range fields {
		for _, c := range f {
			if c < '0' || c > '9' {
				panic("Invalid stone")
			}
		}
		total.Add(total, stones(f, steps))
	}
	return total
}
