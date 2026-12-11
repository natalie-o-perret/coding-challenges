package aoc2021

import "strings"

func Enhance(source string, steps int) string {
	source = strings.ReplaceAll(source, "\r\n", "\n")
	groups := strings.SplitN(strings.TrimSpace(source), "\n\n", 2)
	require(len(groups) == 2, "missing algorithm or image")
	algorithm := strings.Join(strings.Fields(groups[0]), "")
	require(len(algorithm) == 512, "algorithm must have 512 entries")
	for _, c := range algorithm {
		require(c == '.' || c == '#', "invalid algorithm pixel")
	}
	rows := grid(groups[1], ".#")
	exceptions := map[point]bool{}
	for y, row := range rows {
		for x := range row {
			if row[x] == '#' {
				exceptions[point{x, y}] = true
			}
		}
	}
	background := false
	for step := 0; step < steps; step++ {
		index := 0
		if background {
			index = 511
		}
		nextBackground := algorithm[index] == '#'
		next := map[point]bool{}
		if len(exceptions) > 0 {
			first := true
			minX, minY, maxX, maxY := 0, 0, 0, 0
			for p := range exceptions {
				if first {
					minX, maxX, minY, maxY = p.x, p.x, p.y, p.y
					first = false
				}
				minX = min(minX, p.x)
				maxX = max(maxX, p.x)
				minY = min(minY, p.y)
				maxY = max(maxY, p.y)
			}
			for y := minY - 1; y <= maxY+1; y++ {
				for x := minX - 1; x <= maxX+1; x++ {
					value := 0
					for b := y - 1; b <= y+1; b++ {
						for a := x - 1; a <= x+1; a++ {
							value *= 2
							if background != exceptions[point{a, b}] {
								value++
							}
						}
					}
					if (algorithm[value] == '#') != nextBackground {
						next[point{x, y}] = true
					}
				}
			}
		}
		exceptions, background = next, nextBackground
	}
	require(!background, "infinitely many lit pixels")
	return answer(len(exceptions))
}

func Day20(source string, part int) string {
	steps := 2
	if part == 2 {
		steps = 50
	}
	return Enhance(source, steps)
}
