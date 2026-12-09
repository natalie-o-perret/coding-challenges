package day05

import (
	"fmt"
	"strings"
)

func Solve(s string, p int) string {
	blocks := strings.SplitN(strings.TrimRight(s, "\n"), "\n\n", 2)
	if len(blocks) != 2 {
		panic("drawing")
	}
	rows := strings.Split(blocks[0], "\n")
	n := len(strings.Fields(rows[len(rows)-1]))
	stacks := make([][]byte, n)
	for y := len(rows) - 2; y >= 0; y-- {
		for i := 0; i < n; i++ {
			x := 1 + 4*i
			if x < len(rows[y]) && rows[y][x] != ' ' {
				stacks[i] = append(stacks[i], rows[y][x])
			}
		}
	}
	for _, l := range strings.Split(blocks[1], "\n") {
		var count, a, b int
		got, e := fmt.Sscanf(l, "move %d from %d to %d", &count, &a, &b)
		a--
		b--
		if e != nil || got != 3 || a < 0 || a >= n || b < 0 || b >= n || count < 0 || count > len(stacks[a]) {
			panic("move")
		}
		if a == b {
			continue
		}
		cut := len(stacks[a]) - count
		cargo := append([]byte(nil), stacks[a][cut:]...)
		stacks[a] = stacks[a][:cut]
		if p == 1 {
			for i, j := 0, len(cargo)-1; i < j; i, j = i+1, j-1 {
				cargo[i], cargo[j] = cargo[j], cargo[i]
			}
		}
		stacks[b] = append(stacks[b], cargo...)
	}
	out := []byte{}
	for _, v := range stacks {
		if len(v) == 0 {
			panic("empty stack")
		}
		out = append(out, v[len(v)-1])
	}
	return string(out)
}
