package aoc2021

import (
	"math/big"
	"strings"
)

func Day02(source string, part int) string {
	horizontal, depth, aim := new(big.Int), new(big.Int), new(big.Int)
	for _, line := range lines(source) {
		fields := strings.Fields(line)
		require(len(fields) == 2, "invalid movement")
		amount, ok := new(big.Int).SetString(fields[1], 10)
		require(ok && amount.Sign() >= 0, "invalid movement distance")
		switch fields[0] {
		case "forward":
			horizontal.Add(horizontal, amount)
			if part == 2 {
				depth.Add(depth, new(big.Int).Mul(aim, amount))
			}
		case "down", "up":
			if fields[0] == "up" {
				amount.Neg(amount)
			}
			if part == 1 {
				depth.Add(depth, amount)
			} else {
				aim.Add(aim, amount)
			}
		default:
			panic("unknown movement")
		}
	}
	return new(big.Int).Mul(horizontal, depth).String()
}
