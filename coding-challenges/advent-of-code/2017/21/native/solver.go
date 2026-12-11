package day21

import "strings"

func pattern(text string) []string {
	rows := strings.Split(text, "/")
	n := len(rows)
	if n < 2 || n > 4 {
		panic("Invalid pattern")
	}
	for _, row := range rows {
		if len(row) != n || strings.Trim(row, ".#") != "" {
			panic("Invalid pattern")
		}
	}
	return rows
}
func CountPixels(source string, iterations int) int64 {
	if iterations < 0 {
		panic("Negative iterations")
	}
	rules := map[string][]string{}
	for _, line := range strings.Split(strings.TrimSpace(source), "\n") {
		pair := strings.Split(strings.TrimSpace(line), " => ")
		if len(pair) != 2 {
			panic("Invalid rule")
		}
		rows, output := pattern(pair[0]), pattern(pair[1])
		n := len(rows)
		if n > 3 || len(output) != n+1 {
			panic("Invalid rule size")
		}
		for i := 0; i < 4; i++ {
			flipped := make([]string, n)
			for y, row := range rows {
				b := []byte(row)
				for l, r := 0, n-1; l < r; l, r = l+1, r-1 {
					b[l], b[r] = b[r], b[l]
				}
				flipped[y] = string(b)
			}
			for _, variant := range [][]string{rows, flipped} {
				key := strings.Join(variant, "/")
				if previous, ok := rules[key]; ok && strings.Join(previous, "/") != strings.Join(output, "/") {
					panic("Conflicting symmetric rules")
				}
				rules[key] = output
			}
			rotated := make([]string, n)
			for y := 0; y < n; y++ {
				b := make([]byte, n)
				for x := 0; x < n; x++ {
					b[x] = rows[n-1-x][y]
				}
				rotated[y] = string(b)
			}
			rows = rotated
		}
	}
	enhance := func(rows []string) []string {
		n := len(rows)
		b := 3
		if n%2 == 0 {
			b = 2
		}
		output := make([]string, n/b*(b+1))
		for y := 0; y < n; y += b {
			for x := 0; x < n; x += b {
				key := make([]string, b)
				for dy := 0; dy < b; dy++ {
					key[dy] = rows[y+dy][x : x+b]
				}
				replacement, ok := rules[strings.Join(key, "/")]
				if !ok {
					panic("Missing rule")
				}
				for dy := 0; dy <= b; dy++ {
					output[y/b*(b+1)+dy] += replacement[dy]
				}
			}
		}
		return output
	}
	type state struct {
		pattern   string
		remaining int
	}
	cache := map[state]int64{}
	var visit func([]string, int) int64
	visit = func(rows []string, remaining int) int64 {
		key := state{strings.Join(rows, "/"), remaining}
		if answer, ok := cache[key]; ok {
			return answer
		}
		image := rows
		steps := remaining
		if steps > 3 {
			steps = 3
		}
		for i := 0; i < steps; i++ {
			image = enhance(image)
		}
		var answer int64
		if remaining <= 3 {
			for _, row := range image {
				answer += int64(strings.Count(row, "#"))
			}
		} else {
			for y := 0; y < 9; y += 3 {
				for x := 0; x < 9; x += 3 {
					block := []string{image[y][x : x+3], image[y+1][x : x+3], image[y+2][x : x+3]}
					answer += visit(block, remaining-3)
				}
			}
		}
		cache[key] = answer
		return answer
	}
	return visit([]string{".#.", "..#", "###"}, iterations)
}
