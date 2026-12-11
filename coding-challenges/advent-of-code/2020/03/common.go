package day03

import "strings"

func Solve(text string, part int) int64 {
	rows := strings.Split(strings.TrimSuffix(strings.ReplaceAll(text, "\r\n", "\n"), "\n"), "\n")
	w := len(rows[0])
	if w == 0 {
		panic("empty map")
	}
	for _, r := range rows {
		if len(r) != w {
			panic("ragged map")
		}
		for _, c := range r {
			if c != '.' && c != '#' {
				panic("invalid map")
			}
		}
	}
	trees := func(dx, dy int) int64 {
		var n int64
		for y := dy; y < len(rows); y += dy {
			if rows[y][(y/dy*dx)%w] == '#' {
				n++
			}
		}
		return n
	}
	if part == 1 {
		return trees(3, 1)
	}
	total := int64(1)
	for _, s := range [][2]int{{1, 1}, {3, 1}, {5, 1}, {7, 1}, {1, 2}} {
		n := trees(s[0], s[1])
		if n != 0 && total > 9223372036854775807/n {
			panic("tree product overflow")
		}
		total *= n
	}
	return total
}
