package warehouse

import (
	"strings"
	"unicode"
)

type point struct{ x, y int }

func Solve(source string, wide bool) int64 {
	parts := strings.SplitN(strings.TrimSpace(strings.ReplaceAll(source, "\r\n", "\n")), "\n\n", 2)
	if len(parts) != 2 {
		panic("Expected warehouse and moves")
	}
	rows := strings.Split(parts[0], "\n")
	w := len(rows[0])
	if w == 0 {
		panic("Empty warehouse")
	}
	scale := 1
	if wide {
		scale = 2
	}
	walls, boxes := map[point]bool{}, map[point]bool{}
	players := []point{}
	for y, row := range rows {
		if len(row) != w {
			panic("Ragged warehouse")
		}
		for x, c := range row {
			if !strings.ContainsRune("#.@O", c) {
				panic("Invalid cell")
			}
			if (x == 0 || x == w-1 || y == 0 || y == len(rows)-1) && c != '#' {
				panic("Warehouse must be enclosed")
			}
			p := point{x * scale, y}
			switch c {
			case '#':
				for i := 0; i < scale; i++ {
					walls[point{p.x + i, y}] = true
				}
			case 'O':
				boxes[p] = true
			case '@':
				players = append(players, p)
			}
		}
	}
	if len(players) != 1 {
		panic("Expected one robot")
	}
	player := players[0]
	for _, c := range parts[1] {
		if unicode.IsSpace(c) {
			continue
		}
		d, ok := map[rune]point{'<': {-1, 0}, '>': {1, 0}, '^': {0, -1}, 'v': {0, 1}}[c]
		if !ok {
			panic("Invalid move")
		}
		target := point{player.x + d.x, player.y + d.y}
		todo := []point{target}
		moving := map[point]bool{}
		blocked := false
		for len(todo) > 0 {
			p := todo[len(todo)-1]
			todo = todo[:len(todo)-1]
			if walls[p] {
				blocked = true
				break
			}
			b := p
			if !boxes[b] {
				b.x--
				if !wide || !boxes[b] {
					continue
				}
			}
			if moving[b] {
				continue
			}
			moving[b] = true
			for i := 0; i < scale; i++ {
				dest := point{b.x + i + d.x, b.y + d.y}
				if !(dest.y == b.y && dest.x >= b.x && dest.x < b.x+scale) {
					todo = append(todo, dest)
				}
			}
		}
		if !blocked {
			for b := range moving {
				delete(boxes, b)
			}
			for b := range moving {
				boxes[point{b.x + d.x, b.y + d.y}] = true
			}
			player = target
		}
	}
	var total int64
	for b := range boxes {
		total += int64(100*b.y + b.x)
	}
	return total
}
