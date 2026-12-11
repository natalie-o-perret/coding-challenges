package aoc2021

import "strings"

func octopusStep(values [][]int) int {
	height, width := len(values), len(values[0])
	queue := []point{}
	flashed := map[point]bool{}
	for y := range values {
		for x := range values[y] {
			values[y][x]++
			if values[y][x] > 9 {
				queue = append(queue, point{x, y})
			}
		}
	}
	for i := 0; i < len(queue); i++ {
		p := queue[i]
		if flashed[p] {
			continue
		}
		flashed[p] = true
		for y := max(0, p.y-1); y < min(height, p.y+2); y++ {
			for x := max(0, p.x-1); x < min(width, p.x+2); x++ {
				q := point{x, y}
				if !flashed[q] {
					values[y][x]++
					if values[y][x] > 9 {
						queue = append(queue, q)
					}
				}
			}
		}
	}
	for p := range flashed {
		values[p.y][p.x] = 0
	}
	return len(flashed)
}

func Day11(source string, part int) string {
	rows := grid(source, "0123456789")
	values := make([][]int, len(rows))
	for y, row := range rows {
		for _, c := range row {
			values[y] = append(values[y], int(c-'0'))
		}
	}
	if part == 1 {
		total := 0
		for i := 0; i < 100; i++ {
			total += octopusStep(values)
		}
		return answer(total)
	}
	seen := map[string]bool{}
	for step := 1; ; step++ {
		var state strings.Builder
		for _, row := range values {
			for _, value := range row {
				state.WriteByte(byte(value))
			}
		}
		key := state.String()
		require(!seen[key], "grid never synchronises")
		seen[key] = true
		if octopusStep(values) == len(rows)*len(rows[0]) {
			return answer(step)
		}
	}
}
