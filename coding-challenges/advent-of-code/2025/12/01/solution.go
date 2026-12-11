package main

import (
	"fmt"
	"os"
	"regexp"
	"sort"
	"strconv"
	"strings"
)

type point struct{ x, y int }

func orientations(cells []point) [][]point {
	unique := map[string][]point{}
	for _, flip := range []int{1, -1} {
		shape := make([]point, len(cells))
		for i, p := range cells {
			shape[i] = point{p.x, p.y * flip}
		}
		for turn := 0; turn < 4; turn++ {
			left, top := shape[0].x, shape[0].y
			for _, p := range shape {
				left = min(left, p.x)
				top = min(top, p.y)
			}
			normal := make([]point, len(shape))
			for i, p := range shape {
				normal[i] = point{p.x - left, p.y - top}
			}
			sort.Slice(normal, func(i, j int) bool {
				if normal[i].y != normal[j].y {
					return normal[i].y < normal[j].y
				}
				return normal[i].x < normal[j].x
			})
			unique[fmt.Sprint(normal)] = normal
			for i, p := range shape {
				shape[i] = point{-p.y, p.x}
			}
		}
	}
	keys := make([]string, 0, len(unique))
	for key := range unique {
		keys = append(keys, key)
	}
	sort.Strings(keys)
	result := make([][]point, 0, len(keys))
	for _, key := range keys {
		result = append(result, unique[key])
	}
	return result
}

func fits(shapes [][]point, width, height int, original []int) bool {
	maxInt := int(^uint(0) >> 1)
	if width <= 0 || height <= 0 || len(original) != len(shapes) || width > maxInt/height {
		panic("invalid region")
	}
	// Keep the search frontier on the shorter side.
	width, height = min(width, height), max(width, height)
	size, area, side, pieces := width*height, 0, 1, 0
	for i, shape := range shapes {
		if original[i] < 0 || original[i] > maxInt/len(shape) {
			panic("invalid count")
		}
		a := original[i] * len(shape)
		if a > size-area {
			return false
		}
		area += a
		pieces += original[i]
		for _, p := range shape {
			side = max(side, max(p.x, p.y)+1)
		}
	}
	// Non-overlapping bounding squares give a guaranteed construction.
	if pieces <= (width/side)*(height/side) {
		return true
	}
	type placement struct {
		shape int
		cells []int
	}
	placements := []placement{}
	byCell := make([][]int, size)
	for index, shape := range shapes {
		if original[index] == 0 {
			continue
		}
		unique := map[string][]int{}
		for _, variant := range orientations(shape) {
			w, h := 0, 0
			for _, p := range variant {
				w = max(w, p.x+1)
				h = max(h, p.y+1)
			}
			for y := 0; y+h <= height; y++ {
				for x := 0; x+w <= width; x++ {
					cells := make([]int, len(variant))
					for j, p := range variant {
						cells[j] = (y+p.y)*width + x + p.x
					}
					sort.Ints(cells)
					unique[fmt.Sprint(cells)] = cells
				}
			}
		}
		if len(unique) == 0 {
			return false
		}
		keys := make([]string, 0, len(unique))
		for key := range unique {
			keys = append(keys, key)
		}
		sort.Strings(keys)
		for _, key := range keys {
			cells := unique[key]
			for _, cell := range cells {
				byCell[cell] = append(byCell[cell], len(placements))
			}
			placements = append(placements, placement{index, cells})
		}
	}
	board := make([]uint64, (size+63)/64)
	counts := append([]int(nil), original...)
	failed := map[string]bool{}
	var pack func(int, int) bool
	pack = func(slack, remaining int) bool {
		if remaining == 0 {
			return true
		}
		key := fmt.Sprint(board, counts)
		if failed[key] {
			return false
		}
		cell := 0
		for cell < size && board[cell/64]&(uint64(1)<<uint(cell%64)) != 0 {
			cell++
		}
		if cell == size {
			return false
		}
		for _, id := range byCell[cell] {
			p := placements[id]
			if counts[p.shape] == 0 {
				continue
			}
			clear := true
			for _, c := range p.cells {
				if board[c/64]&(uint64(1)<<uint(c%64)) != 0 {
					clear = false
					break
				}
			}
			if !clear {
				continue
			}
			for _, c := range p.cells {
				board[c/64] |= uint64(1) << uint(c%64)
			}
			counts[p.shape]--
			answer := pack(slack, remaining-1)
			counts[p.shape]++
			for _, c := range p.cells {
				board[c/64] &^= uint64(1) << uint(c%64)
			}
			if answer {
				return true
			}
		}
		if slack > 0 {
			board[cell/64] |= uint64(1) << uint(cell%64)
			answer := pack(slack-1, remaining)
			board[cell/64] &^= uint64(1) << uint(cell%64)
			if answer {
				return true
			}
		}
		failed[key] = true
		return false
	}
	return pack(size-area, pieces)
}

func number(s string) int {
	n, err := strconv.Atoi(s)
	if err != nil || n < 0 {
		panic("invalid nonnegative number")
	}
	return n
}

func solve(source string) int {
	shapes, regions := [][]point{}, []string{}
	for _, block := range regexp.MustCompile(`\n\s*\n`).Split(strings.TrimSpace(strings.ReplaceAll(source, "\r", "")), -1) {
		lines := strings.Split(block, "\n")
		if regexp.MustCompile(`^\d+:$`).MatchString(lines[0]) {
			if number(strings.TrimSuffix(lines[0], ":")) != len(shapes) || len(lines) < 2 {
				panic("invalid shape index")
			}
			cells := []point{}
			for y, row := range lines[1:] {
				if len(row) != len(lines[1]) {
					panic("ragged shape")
				}
				for x, c := range row {
					if c == '#' {
						cells = append(cells, point{x, y})
					} else if c != '.' {
						panic("invalid shape cell")
					}
				}
			}
			if len(cells) == 0 {
				panic("empty shape")
			}
			left, top := cells[0].x, cells[0].y
			for _, p := range cells {
				left = min(left, p.x)
				top = min(top, p.y)
			}
			for i, p := range cells {
				cells[i] = point{p.x - left, p.y - top}
			}
			shapes = append(shapes, cells)
		} else {
			regions = append(regions, lines...)
		}
	}
	if len(shapes) == 0 {
		panic("missing shapes")
	}
	total := 0
	pattern := regexp.MustCompile(`^(\d+)x(\d+):\s*(\d+(?:\s+\d+)*)$`)
	for _, line := range regions {
		m := pattern.FindStringSubmatch(strings.TrimSpace(line))
		if m == nil {
			panic("invalid region")
		}
		counts := []int{}
		for _, value := range strings.Fields(m[3]) {
			counts = append(counts, number(value))
		}
		if fits(shapes, number(m[1]), number(m[2]), counts) {
			total++
		}
	}
	return total
}

func main() {
	cup := []point{{0, 0}, {1, 0}, {2, 0}, {0, 1}, {0, 2}, {1, 2}, {2, 2}}
	if !fits([][]point{cup}, 4, 4, []int{2}) || fits([][]point{cup}, 3, 5, []int{2}) ||
		!fits([][]point{{{0, 0}, {1, 0}, {2, 0}}}, 1, 3, []int{1}) ||
		len(orientations([]point{{0, 0}, {0, 1}, {0, 2}, {1, 2}})) != 8 ||
		solve("0:\n##\n\n2x2: 2\n1x3: 2\n") != 1 {
		panic("packing tests failed")
	}
	input, err := os.ReadFile("../input.txt")
	if err != nil {
		panic(err)
	}
	fmt.Printf("Go: %d\n", solve(string(input)))
}
