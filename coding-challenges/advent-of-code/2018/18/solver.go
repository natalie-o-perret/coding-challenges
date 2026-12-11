package puzzle

import (
	"strings"
)

func Solve(source string, minutes int) int {
	if minutes < 0 {
		panic("Negative minute count")
	}
	rows := strings.Split(strings.TrimSpace(source), "\n")
	w, h := len(strings.TrimSuffix(rows[0], "\r")), len(rows)
	var b strings.Builder
	for _, r := range rows {
		r = strings.TrimSuffix(r, "\r")
		if len(r) != w || w == 0 {
			panic("Invalid grid")
		}
		for _, c := range r {
			if !strings.ContainsRune(".|#", c) {
				panic("Invalid grid")
			}
		}
		b.WriteString(r)
	}
	state := b.String()
	seen := map[string]int{}
	t := 0
	for t < minutes {
		if old, ok := seen[state]; ok {
			period := t - old
			skip := (minutes - t) / period
			if skip > 0 {
				t += skip * period
				continue
			}
		}
		seen[state] = t
		next := []byte(state)
		for y := 0; y < h; y++ {
			for x := 0; x < w; x++ {
				trees, yards := 0, 0
				for ny := max(0, y-1); ny < min(h, y+2); ny++ {
					for nx := max(0, x-1); nx < min(w, x+2); nx++ {
						if nx != x || ny != y {
							if state[ny*w+nx] == '|' {
								trees++
							}
							if state[ny*w+nx] == '#' {
								yards++
							}
						}
					}
				}
				c := state[y*w+x]
				if c == '.' && trees >= 3 {
					next[y*w+x] = '|'
				} else if c == '|' && yards >= 3 {
					next[y*w+x] = '#'
				} else if c == '#' && (trees == 0 || yards == 0) {
					next[y*w+x] = '.'
				}
			}
		}
		state = string(next)
		t++
	}
	return strings.Count(state, "|") * strings.Count(state, "#")
}
func Check() {
	cycle := "#....|..|.|.\n..|.#.#||...\n..#|.|..|#|#\n#..##|||.#|.\n...|#|||#...\n|||#||##|#..\n#....|.||###\n|||||||##.#|\n.#|.|.#.|###\n.|.|.#.|#...\n....|.||..||\n.|##.#||.|||"
	if Solve(cycle, 10) != 160 || Solve(cycle, 1000000000) != 360 {
		panic("Cycle self-check failed")
	}
	if Solve(".#.#...|#.\n.....#|##|\n.|..|...#.\n..|#.....#\n#.#|||#|#|\n...#.||...\n.|....|...\n||...#|.#|\n|.||||..|.\n...#.|..|.", 10) != 1147 || Solve(".|\n#.", 1000000000) != 0 {
		panic("Self-check failed")
	}
}
