package jigsaw

import (
	"fmt"
	"math/big"
	"strconv"
	"strings"
)

type variant struct {
	tile                     int
	id                       uint64
	grid                     []string
	top, bottom, left, right string
}

func rotate(grid []string) []string {
	result := make([]string, len(grid[0]))
	for x := range result {
		row := make([]byte, len(grid))
		for y := range row {
			row[y] = grid[len(grid)-1-y][x]
		}
		result[x] = string(row)
	}
	return result
}

func orientations(grid []string) [][]string {
	result := make([][]string, 0, 8)
	flipped := make([]string, len(grid))
	for y, row := range grid {
		bytes := []byte(row)
		for i, j := 0, len(bytes)-1; i < j; i, j = i+1, j-1 {
			bytes[i], bytes[j] = bytes[j], bytes[i]
		}
		flipped[y] = string(bytes)
	}
	for _, image := range [][]string{grid, flipped} {
		for range 4 {
			result = append(result, image)
			image = rotate(image)
		}
	}
	return result
}

func arrange(source string) ([]variant, int) {
	blocks := strings.Split(strings.TrimSpace(strings.ReplaceAll(source, "\r\n", "\n")), "\n\n")
	all := []variant{}
	ids := map[uint64]bool{}
	byTop, byLeft := map[string][]int{}, map[string][]int{}
	size := 0
	for tile, block := range blocks {
		lines := strings.Split(block, "\n")
		if !strings.HasPrefix(lines[0], "Tile ") || !strings.HasSuffix(lines[0], ":") {
			panic("expected Tile <positive id>:")
		}
		label := lines[0][5 : len(lines[0])-1]
		for _, c := range label {
			if c < '0' || c > '9' {
				panic("invalid tile id")
			}
		}
		id, err := strconv.ParseUint(label, 10, 64)
		if err != nil || id == 0 || ids[id] {
			panic("invalid or duplicate tile id")
		}
		ids[id] = true
		grid := lines[1:]
		if len(grid) < 3 || (size != 0 && len(grid) != size) {
			panic("tile dimensions differ or smaller than 3")
		}
		size = len(grid)
		for _, row := range grid {
			if len(row) != size || strings.Trim(row, ".#") != "" {
				panic("tiles must be square . and # grids")
			}
		}
		for _, image := range orientations(grid) {
			left, right := make([]byte, size), make([]byte, size)
			for y, row := range image {
				left[y], right[y] = row[0], row[size-1]
			}
			v := variant{tile, id, image, image[0], image[size-1], string(left), string(right)}
			index := len(all)
			all = append(all, v)
			byTop[v.top] = append(byTop[v.top], index)
			byLeft[v.left] = append(byLeft[v.left], index)
		}
	}
	width := 1
	for width*width < len(blocks) {
		width++
	}
	if width*width != len(blocks) {
		panic("expected square tile count")
	}
	used := make([]bool, len(blocks))
	placed := make([]variant, 0, len(blocks))
	indices := make([]int, len(all))
	for i := range indices {
		indices[i] = i
	}
	var search func() bool
	search = func() bool {
		position := len(placed)
		if position == len(blocks) {
			return true
		}
		candidates := indices
		if position%width != 0 {
			candidates = byLeft[placed[position-1].right]
		} else if position >= width {
			candidates = byTop[placed[position-width].bottom]
		}
		for _, index := range candidates {
			v := all[index]
			if used[v.tile] || (position >= width && v.top != placed[position-width].bottom) {
				continue
			}
			used[v.tile] = true
			placed = append(placed, v)
			if search() {
				return true
			}
			placed = placed[:position]
			used[v.tile] = false
		}
		return false
	}
	if !search() {
		panic("no complete tile arrangement")
	}
	return placed, width
}

var monster = []string{"                  # ", "#    ##    ##    ###", " #  #  #  #  #  #   "}

func monsterCells(image []string) map[[2]int]bool {
	covered := map[[2]int]bool{}
	for y := 0; y+3 <= len(image); y++ {
		for x := 0; x+20 <= len(image[0]); x++ {
			matches := true
			for dy, row := range monster {
				for dx, c := range row {
					if c == '#' && image[y+dy][x+dx] != '#' {
						matches = false
					}
				}
			}
			if matches {
				for dy, row := range monster {
					for dx, c := range row {
						if c == '#' {
							covered[[2]int{y + dy, x + dx}] = true
						}
					}
				}
			}
		}
	}
	return covered
}

func roughness(image []string) int {
	total, maximum := 0, 0
	for _, row := range image {
		total += strings.Count(row, "#")
	}
	for _, oriented := range orientations(image) {
		maximum = max(maximum, len(monsterCells(oriented)))
	}
	return total - maximum
}

func Solve(source string, part int) string {
	placed, width := arrange(source)
	if part == 1 {
		product := big.NewInt(1)
		for _, index := range []int{0, width - 1, len(placed) - width, len(placed) - 1} {
			product.Mul(product, new(big.Int).SetUint64(placed[index].id))
		}
		return product.String()
	}
	if part != 2 {
		panic("part must be 1 or 2")
	}
	size := len(placed[0].grid)
	image := []string{}
	for row := range width {
		for y := 1; y < size-1; y++ {
			line := ""
			for column := range width {
				line += placed[row*width+column].grid[y][1 : size-1]
			}
			image = append(image, line)
		}
	}
	return strconv.Itoa(roughness(image))
}

func Check() {
	blocks := []string{}
	for i := 1; i <= 4; i++ {
		blocks = append(blocks, fmt.Sprintf("Tile %d:\n...\n.#.\n...", i))
	}
	tiny := strings.Join(blocks, "\n\n")
	if Solve(tiny, 1) != "24" || Solve(tiny, 2) != "4" {
		panic("arrangement assertion")
	}
	grid := [][]byte{[]byte(strings.Repeat(".", 21)), []byte(strings.Repeat(".", 21)), []byte(strings.Repeat(".", 21))}
	for offset := range 2 {
		for y, row := range monster {
			for x, c := range row {
				if c == '#' {
					grid[y][x+offset] = '#'
				}
			}
		}
	}
	image := []string{string(grid[0]), string(grid[1]), string(grid[2])}
	if roughness(image) != 0 || len(monsterCells(image)) <= 15 {
		panic("overlapping monster assertion")
	}
	if strings.Join(rotate(rotate(rotate(rotate([]string{"#..", ".##"})))), "\n") != "#..\n.##" {
		panic("rotation assertion")
	}
}
