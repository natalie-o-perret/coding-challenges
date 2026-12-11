package main

import (
	"fmt"
	"math/big"
	"os"
	"strings"
)

func lines(s string) []string {
	s = strings.TrimSpace(strings.ReplaceAll(s, "\r", ""))
	if s == "" {
		return nil
	}
	return strings.Split(s, "\n")
}
func addChecked(a, b int64) int64 {
	n := new(big.Int).Add(big.NewInt(a), big.NewInt(b))
	if !n.IsInt64() {
		panic("answer overflow")
	}
	return n.Int64()
}
func possible(target *big.Int, ns []*big.Int, concat bool) bool {
	if len(ns) == 1 {
		return target.Cmp(ns[0]) == 0
	}
	n := ns[len(ns)-1]
	rest := ns[:len(ns)-1]
	if target.Cmp(n) >= 0 && possible(new(big.Int).Sub(target, n), rest, concat) {
		return true
	}
	if n.Sign() == 0 {
		if target.Sign() == 0 {
			return true
		}
	} else {
		q, r := new(big.Int), new(big.Int)
		q.QuoRem(target, n, r)
		if r.Sign() == 0 && possible(q, rest, concat) {
			return true
		}
	}
	if concat {
		scale := new(big.Int).Exp(big.NewInt(10), big.NewInt(int64(len(n.String()))), nil)
		q, r := new(big.Int), new(big.Int)
		q.QuoRem(target, scale, r)
		if r.Cmp(n) == 0 && possible(q, rest, concat) {
			return true
		}
	}
	return false
}
func solve(source string, part2 bool) int64 {
	total := int64(0)
	for _, line := range lines(source) {
		f := strings.Split(line, ":")
		if len(f) != 2 {
			panic("invalid equation")
		}
		parse := func(s string) *big.Int {
			n, ok := new(big.Int).SetString(strings.TrimSpace(s), 10)
			if !ok || n.Sign() < 0 {
				panic("invalid nonnegative number")
			}
			return n
		}
		target := parse(f[0])
		ns := []*big.Int{}
		for _, s := range strings.Fields(f[1]) {
			ns = append(ns, parse(s))
		}
		if len(ns) == 0 {
			panic("empty equation")
		}
		if possible(target, ns, part2) {
			if !target.IsInt64() {
				panic("answer overflow")
			}
			total = addChecked(total, target.Int64())
		}
	}
	return total
}

func main() {
	if solve("10: 5 5\n15: 1 5\n20: 2 3 4\n123: 1 2 3\n7: 9 9\n", false) != 30 || solve("10: 5 5\n15: 1 5\n20: 2 3 4\n123: 1 2 3\n7: 9 9\n", true) != 168 {
		panic("example assertion failed")
	}
	s, e := os.ReadFile("../input.txt")
	if e != nil {
		panic(e)
	}
	fmt.Printf("Go: %d\n", solve(string(s), false))
}
