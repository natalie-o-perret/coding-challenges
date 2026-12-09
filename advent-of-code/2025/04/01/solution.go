package main

import (
	"fmt"
	"os"
	"strings"
)

type point struct{ x, y int }

func neighbours(p point) [8]point {
	return [8]point{{p.x - 1, p.y - 1}, {p.x, p.y - 1}, {p.x + 1, p.y - 1}, {p.x - 1, p.y}, {p.x + 1, p.y}, {p.x - 1, p.y + 1}, {p.x, p.y + 1}, {p.x + 1, p.y + 1}}
}

func accessible(rolls map[point]bool, p point) bool {
	count := 0
	for _, n := range neighbours(p) {
		if rolls[n] {
			count++
		}
	}
	return count < 4
}

func accessibleRolls(source string, repeat bool) int {
	rows := strings.Split(strings.TrimRight(source, "\r\n"), "\n")
	for y := range rows {
		rows[y] = strings.TrimRight(rows[y], "\r")
	}
	width := len(rows[0])
	if width == 0 {
		panic("empty grid")
	}
	rolls := map[point]bool{}
	for y, row := range rows {
		if len(row) != width {
			panic("nonrectangular grid")
		}
		for x, cell := range row {
			if cell != '.' && cell != '@' {
				panic("invalid grid cell")
			}
			if cell == '@' {
				rolls[point{x, y}] = true
			}
		}
	}
	pending := []point{}
	for p := range rolls {
		if accessible(rolls, p) {
			pending = append(pending, p)
		}
	}
	if !repeat {
		return len(pending)
	}
	removed := 0
	for len(pending) > 0 {
		p := pending[len(pending)-1]
		pending = pending[:len(pending)-1]
		if !rolls[p] {
			continue
		}
		delete(rolls, p)
		removed++
		for _, n := range neighbours(p) {
			if rolls[n] && accessible(rolls, n) {
				pending = append(pending, n)
			}
		}
	}
	return removed
}

func main() {
	if accessibleRolls("@@@\n@@@\n@@@", false) != 4 || accessibleRolls("@@@\n@@@\n@@@", true) != 9 || accessibleRolls("@@@@\n@@@@\n@@@@\n@@@@", true) != 4 || accessibleRolls("@..\n.@.\n..@", true) != 3 || accessibleRolls(".", true) != 0 || accessibleRolls("@", false) != 1 {
		panic("roll assertions failed")
	}
	input, err := os.ReadFile("../input.txt")
	if err != nil {
		panic(err)
	}
	fmt.Printf("Go: %d\n", accessibleRolls(string(input), false))
}
