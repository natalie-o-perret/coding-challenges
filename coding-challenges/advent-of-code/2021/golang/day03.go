package aoc2021

import "math/big"

func binary(text string) *big.Int {
	value, ok := new(big.Int).SetString(text, 2)
	require(ok, "invalid binary value")
	return value
}

func Day03(source string, part int) string {
	rows := grid(source, "01")
	width := len(rows[0])
	if part == 1 {
		gamma := make([]byte, width)
		for i := range gamma {
			ones := 0
			for _, row := range rows {
				if row[i] == '1' {
					ones++
				}
			}
			gamma[i] = '0'
			if 2*ones >= len(rows) {
				gamma[i] = '1'
			}
		}
		first := binary(string(gamma))
		mask := new(big.Int).Sub(new(big.Int).Lsh(big.NewInt(1), uint(width)), big.NewInt(1))
		return new(big.Int).Mul(first, new(big.Int).Xor(first, mask)).String()
	}
	rating := func(most bool) *big.Int {
		candidates := append([]string(nil), rows...)
		for i := 0; i < width && len(candidates) > 1; i++ {
			ones := 0
			for _, row := range candidates {
				if row[i] == '1' {
					ones++
				}
			}
			zeros := len(candidates) - ones
			bit := byte('0')
			if zeros == 0 || ones > 0 && (most && ones >= zeros || !most && ones < zeros) {
				bit = '1'
			}
			next := []string{}
			for _, row := range candidates {
				if row[i] == bit {
					next = append(next, row)
				}
			}
			candidates = next
		}
		require(len(candidates) > 0, "empty rating")
		return binary(candidates[0])
	}
	return new(big.Int).Mul(rating(true), rating(false)).String()
}
