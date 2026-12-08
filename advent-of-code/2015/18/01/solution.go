package main

import (
	"fmt"
	"os"
	"strings"
)

func solve(source string, steps int, stuck bool) int {
	rows := strings.Split(strings.TrimRight(source, "\r\n"), "\n")
	height, width := len(rows), len(strings.TrimSuffix(rows[0], "\r"))
	if steps < 0 || width == 0 {
		panic("invalid grid or step count")
	}
	corner := func(x, y int) bool { return (x == 0 || x == width-1) && (y == 0 || y == height-1) }
	lights := make([][]bool, height)
	for y, raw := range rows {
		row := strings.TrimSuffix(raw, "\r")
		if len(row) != width {
			panic("nonrectangular grid")
		}
		lights[y] = make([]bool, width)
		for x := 0; x < width; x++ {
			if row[x] != '#' && row[x] != '.' {
				panic("invalid cell")
			}
			lights[y][x] = row[x] == '#' || (stuck && corner(x, y))
		}
	}
	for step := 0; step < steps; step++ {
		next := make([][]bool, height)
		for y := 0; y < height; y++ {
			next[y] = make([]bool, width)
			for x := 0; x < width; x++ {
				neighbours := 0
				for dy := -1; dy <= 1; dy++ {
					for dx := -1; dx <= 1; dx++ {
						nx, ny := x+dx, y+dy
						if (dx != 0 || dy != 0) && nx >= 0 && nx < width && ny >= 0 && ny < height && lights[ny][nx] {
							neighbours++
						}
					}
				}
				next[y][x] = (stuck && corner(x, y)) || neighbours == 3 || (neighbours == 2 && lights[y][x])
			}
		}
		lights = next
	}
	count := 0
	for _, row := range lights {
		for _, on := range row {
			if on {
				count++
			}
		}
	}
	return count
}

func main() {
	sample := ".#.#.#\n...##.\n#....#\n..#...\n#.#..#\n####.."
	for _, test := range []struct {
		input string
		steps int
		stuck bool
		want  int
	}{
		{sample, 4, false, 4}, {sample, 5, true, 17}, {"...\n...\n...", 100, false, 0},
		{"...\n...\n...", 100, true, 4}, {"...\n...\n...", 0, true, 4},
		{"###\n...", 1, false, 2}, {"###", 1, false, 1}, {".", 100, true, 1},
		{"...", 100, true, 2}, {".\n.\n.", 100, true, 2}, {"#", 1, false, 0},
	} {
		if solve(test.input, test.steps, test.stuck) != test.want {
			panic("self-check failed")
		}
	}
	input, err := os.ReadFile("../input.txt")
	if err != nil {
		panic(err)
	}
	fmt.Printf("Go: %d\n", solve(string(input), 100, false))
}
