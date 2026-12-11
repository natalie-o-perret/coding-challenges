package solver

import "strings"

func parse(text string) uint32 {
	rows := strings.Split(strings.ReplaceAll(strings.TrimSpace(text), "\r", ""), "\n")
	if len(rows) != 5 {
		panic("invalid bug grid")
	}
	var mask uint32
	for y, r := range rows {
		if len(r) != 5 {
			panic("invalid bug grid")
		}
		for x, c := range r {
			if c != '.' && c != '#' {
				panic("invalid cell")
			}
			if c == '#' {
				mask |= 1 << uint(5*y+x)
			}
		}
	}
	return mask
}
func neighbours(i int, recursive bool) [][2]int {
	x, y := i%5, i/5
	var result [][2]int
	for _, d := range [][2]int{{1, 0}, {-1, 0}, {0, 1}, {0, -1}} {
		dx, dy := d[0], d[1]
		nx, ny := x+dx, y+dy
		if recursive && nx == 2 && ny == 2 {
			for k := 0; k < 5; k++ {
				j := 20 + k
				if dx == 1 {
					j = k * 5
				} else if dx == -1 {
					j = k*5 + 4
				} else if dy == 1 {
					j = k
				}
				result = append(result, [2]int{1, j})
			}
		} else if recursive && (nx < 0 || nx > 4 || ny < 0 || ny > 4) {
			j := 17
			if nx < 0 {
				j = 11
			} else if nx > 4 {
				j = 13
			} else if ny < 0 {
				j = 7
			}
			result = append(result, [2]int{-1, j})
		} else if nx >= 0 && nx < 5 && ny >= 0 && ny < 5 {
			result = append(result, [2]int{0, ny*5 + nx})
		}
	}
	return result
}
func step(levels map[int]uint32, recursive bool) map[int]uint32 {
	lo, hi := 0, 0
	for l := range levels {
		if l < lo {
			lo = l
		}
		if l > hi {
			hi = l
		}
	}
	if recursive {
		lo--
		hi++
	}
	result := map[int]uint32{}
	for l := lo; l <= hi; l++ {
		var mask uint32
		for i := 0; i < 25; i++ {
			if recursive && i == 12 {
				continue
			}
			n := uint32(0)
			for _, p := range neighbours(i, recursive) {
				n += (levels[l+p[0]] >> uint(p[1])) & 1
			}
			if n == 1 || n == 2 && levels[l]&(1<<uint(i)) == 0 {
				mask |= 1 << uint(i)
			}
		}
		if mask != 0 {
			result[l] = mask
		}
	}
	return result
}
func Solve(text string, recursive bool, minutes int) uint32 {
	mask := parse(text)
	if recursive {
		levels := map[int]uint32{0: mask &^ (1 << 12)}
		for t := 0; t < minutes; t++ {
			levels = step(levels, true)
		}
		var n uint32
		for _, m := range levels {
			for m != 0 {
				m &= m - 1
				n++
			}
		}
		return n
	}
	seen := map[uint32]bool{}
	for !seen[mask] {
		seen[mask] = true
		mask = step(map[int]uint32{0: mask}, false)[0]
	}
	return mask
}
func Checks() {
	s := "....#\n#..#.\n#..##\n..#..\n#...."
	if Solve(s, false, 200) != 2129920 || Solve(s, true, 10) != 99 || Solve(".....\n.....\n..#..\n.....\n.....", true, 0) != 0 {
		panic("bug self-check failed")
	}
}
func Answer(text string, part2 bool) uint32 { return Solve(text, part2, 200) }
