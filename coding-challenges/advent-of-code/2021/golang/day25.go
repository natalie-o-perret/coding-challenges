package aoc2021

import "strings"

func Day25(source string, part int) string {
	rows := grid(source, ".>v")
	height, width := len(rows), len(rows[0])
	state := strings.Join(rows, "")
	seen := map[string]bool{}
	for step := 1; ; step++ {
		require(!seen[state], "cucumbers move forever")
		seen[state] = true
		east := []byte(state)
		for y := 0; y < height; y++ {
			for x := 0; x < width; x++ {
				a, b := y*width+x, y*width+(x+1)%width
				if state[a] == '>' && state[b] == '.' {
					east[a], east[b] = '.', '>'
				}
			}
		}
		south := append([]byte(nil), east...)
		for y := 0; y < height; y++ {
			for x := 0; x < width; x++ {
				a, b := y*width+x, ((y+1)%height)*width+x
				if east[a] == 'v' && east[b] == '.' {
					south[a], south[b] = '.', 'v'
				}
			}
		}
		next := string(south)
		if next == state {
			return answer(step)
		}
		state = next
	}
}
