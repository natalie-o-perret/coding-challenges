package solver

import "strings"

func Solve(text string, part int) uint64 {
	blocks := strings.Split(strings.TrimSpace(strings.ReplaceAll(text, "\r", "")), "\n\n")
	if len(blocks) != 2 {
		panic("Expected towels and designs")
	}
	towels := strings.Split(blocks[0], ", ")
	var total uint64
	for _, d := range strings.Split(blocks[1], "\n") {
		dp := make([]uint64, len(d)+1)
		dp[0] = 1
		for i := 1; i <= len(d); i++ {
			for _, t := range towels {
				if len(t) == 0 {
					panic("Empty towel")
				}
				if i >= len(t) && d[i-len(t):i] == t {
					v := dp[i] + dp[i-len(t)]
					if v < dp[i] {
						panic("Overflow")
					}
					dp[i] = v
				}
			}
		}
		n := dp[len(d)]
		if part == 1 && n > 0 {
			n = 1
		}
		next := total + n
		if next < total {
			panic("Overflow")
		}
		total = next
	}
	return total
}
