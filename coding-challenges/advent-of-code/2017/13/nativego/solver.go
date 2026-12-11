package day13

import (
	"math"
	"math/big"
	"strconv"
	"strings"
)

func Solve(source string, part int) int64 {
	layers := [][3]int64{}
	for _, line := range strings.Split(strings.TrimSpace(source), "\n") {
		f := strings.Split(strings.TrimSpace(line), ": ")
		if len(f) != 2 {
			panic("invalid layer")
		}
		d, e := strconv.ParseInt(f[0], 10, 64)
		r, e2 := strconv.ParseInt(f[1], 10, 64)
		if e != nil || e2 != nil || d < 0 || r < 1 || r > 1<<62 {
			panic("invalid layer")
		}
		layers = append(layers, [3]int64{d, 2 * (r - 1), r})
	}
	if part == 1 {
		sum := int64(0)
		for _, l := range layers {
			if l[1] == 0 || l[0]%l[1] == 0 {
				if l[0] != 0 && l[2] > math.MaxInt64/l[0] {
					panic("severity overflow")
				}
				term := l[0] * l[2]
				if term > math.MaxInt64-sum {
					panic("severity overflow")
				}
				sum += term
			}
		}
		return sum
	}
	period := big.NewInt(1)
	for _, l := range layers {
		if l[1] == 0 {
			return -1
		}
		p := big.NewInt(l[1])
		gcd := new(big.Int).GCD(nil, nil, period, p)
		period.Div(period, gcd)
		period.Mul(period, p)
	}
	for delay := int64(0); delay >= 0; delay++ {
		if big.NewInt(delay).Cmp(period) >= 0 {
			return -1
		}
		safe := true
		for _, l := range layers {
			if (uint64(delay)%uint64(l[1])+uint64(l[0])%uint64(l[1]))%uint64(l[1]) == 0 {
				safe = false
				break
			}
		}
		if safe {
			return delay
		}
	}
	panic("delay exceeds supported integer range")
}
