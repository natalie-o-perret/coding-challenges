package solver

import (
	"strconv"
	"strings"
)

type Key struct {
	C    byte
	X, Y int
}

var commands = "A^v<>"

func pad(rows []string) []Key {
	p := []Key{}
	for y, r := range rows {
		for x := 0; x < len(r); x++ {
			if r[x] != ' ' {
				p = append(p, Key{r[x], x, y})
			}
		}
	}
	return p
}
func costs(pad []Key, lower [128][128]uint64) [128][128]uint64 {
	var result [128][128]uint64
	const inf = uint64(1 << 62)
	for source, a := range pad {
		d := make([]uint64, len(pad)*5)
		used := make([]bool, len(d))
		for i := range d {
			d[i] = inf
		}
		d[source*5] = 0
		for range d {
			state := -1
			for i := range d {
				if !used[i] && (state < 0 || d[i] < d[state]) {
					state = i
				}
			}
			used[state] = true
			p, last := state/5, state%5
			for _, move := range []struct {
				c      byte
				dx, dy int
			}{{'^', 0, -1}, {'v', 0, 1}, {'<', -1, 0}, {'>', 1, 0}} {
				for q, b := range pad {
					if b.X == pad[p].X+move.dx && b.Y == pad[p].Y+move.dy {
						v := q*5 + strings.IndexByte(commands, move.c)
						n := d[state] + lower[commands[last]][move.c]
						if n < d[v] {
							d[v] = n
						}
					}
				}
			}
		}
		for target, b := range pad {
			best := inf
			for k := 0; k < 5; k++ {
				n := d[target*5+k] + lower[commands[k]]['A']
				if n < best {
					best = n
				}
			}
			result[a.C][b.C] = best
		}
	}
	return result
}
func Solve(text string, depth int) uint64 {
	var lower [128][128]uint64
	for i := range lower {
		for j := range lower[i] {
			lower[i][j] = 1
		}
	}
	for i := 0; i < depth; i++ {
		lower = costs(pad([]string{" ^A", "<v>"}), lower)
	}
	numeric := costs(pad([]string{"789", "456", "123", " 0A"}), lower)
	var total uint64
	for _, code := range strings.Split(strings.TrimSpace(text), "\n") {
		code = strings.TrimSpace(code)
		if len(code) < 2 || code[len(code)-1] != 'A' {
			panic("Invalid code")
		}
		for _, c := range code[:len(code)-1] {
			if c < '0' || c > '9' {
				panic("Invalid digit")
			}
		}
		value, e := strconv.ParseUint(code[:len(code)-1], 10, 64)
		if e != nil {
			panic(e)
		}
		prev := byte('A')
		var n uint64
		for i := 0; i < len(code); i++ {
			c := code[i]
			n += numeric[prev][c]
			prev = c
		}
		if value > 0 && n > ^uint64(0)/value {
			panic("Overflow")
		}
		term := value * n
		if total+term < total {
			panic("Overflow")
		}
		total += term
	}
	return total
}
