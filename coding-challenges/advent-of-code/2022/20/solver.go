package day20

import (
	"math"
	"math/big"
	"strconv"
	"strings"
)

func Solve(s string, p int) string {
	values := []int64{}
	zero := -1
	for _, l := range strings.Fields(s) {
		v, e := strconv.ParseInt(l, 10, 64)
		if e != nil {
			panic(e)
		}
		if p == 2 {
			if v > math.MaxInt64/811589153 || v < math.MinInt64/811589153 {
				panic("decryption multiplication overflow")
			}
			v *= 811589153
		}
		if v == 0 {
			if zero != -1 {
				panic("multiple zeroes")
			}
			zero = len(values)
		}
		values = append(values, v)
	}
	n := len(values)
	if n < 2 || zero < 0 {
		panic("mixing input")
	}
	order := make([]int, n)
	for i := range order {
		order[i] = i
	}
	rounds := 1
	if p == 2 {
		rounds = 10
	}
	for r := 0; r < rounds; r++ {
		for id, v := range values {
			old := 0
			for order[old] != id {
				old++
			}
			order = append(order[:old], order[old+1:]...)
			position := int((int64(old) + v%int64(n-1) + int64(n-1)) % int64(n-1))
			order = append(order, 0)
			copy(order[position+1:], order[position:])
			order[position] = id
		}
	}
	at := 0
	for order[at] != zero {
		at++
	}
	total := new(big.Int)
	for _, offset := range []int{1000, 2000, 3000} {
		total.Add(total, big.NewInt(values[order[(at+offset)%n]]))
	}
	return total.String()
}
