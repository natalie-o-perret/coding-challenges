package main

import (
	"fmt"
	"os"
	"strings"
)

func solve(source string) int {
	rows := strings.Split(strings.TrimRight(strings.ReplaceAll(source, "\r\n", "\n"), "\n"), "\n")
	width, startY, startX, starts := len(rows[0]), 0, 0, 0
	if width == 0 {
		panic("empty manifold")
	}
	for y, row := range rows {
		if len(row) != width {
			panic("ragged manifold")
		}
		for x, c := range row {
			if c == 'S' {
				startY, startX = y, x
				starts++
			} else if c != '.' && c != '^' {
				panic("invalid manifold")
			}
		}
	}
	if starts != 1 {
		panic("expected one start")
	}
	beams := make([]bool, width)
	beams[startX] = true
	total := 0
	for _, row := range rows[startY+1:] {
		following := make([]bool, width)
		for col, active := range beams {
			if !active {
				continue
			}
			if row[col] == '^' {
				total++
				if col > 0 {
					following[col-1] = true
				}
				if col+1 < width {
					following[col+1] = true
				}
			} else {
				following[col] = true
			}
		}
		beams = following
	}
	return total
}

func main() {
	if solve("..S..\n.....\n..^..\n.^.^.\n..^..\n.....\n") != 4 || solve("S\n^\n^\n") != 1 {
		panic("assertion failed")
	}
	source, err := os.ReadFile("../input.txt")
	if err != nil {
		panic(err)
	}
	fmt.Printf("Go: %d\n", solve(string(source)))
}
