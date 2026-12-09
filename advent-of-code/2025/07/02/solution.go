package main

import (
	"fmt"
	"math/big"
	"os"
	"strings"
)

func solve(source string) *big.Int {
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
	beams := make([]big.Int, width)
	beams[startX].SetInt64(1)
	escaped := new(big.Int)
	for _, row := range rows[startY+1:] {
		following := make([]big.Int, width)
		for col := range beams {
			destinations := []int{col}
			if row[col] == '^' {
				destinations = []int{col - 1, col + 1}
			}
			for _, dest := range destinations {
				if dest >= 0 && dest < width {
					following[dest].Add(&following[dest], &beams[col])
				} else {
					escaped.Add(escaped, &beams[col])
				}
			}
		}
		beams = following
	}
	for i := range beams {
		escaped.Add(escaped, &beams[i])
	}
	return escaped
}

func main() {
	if solve("..S..\n.....\n..^..\n.^.^.\n..^..\n.....\n").String() != "6" || solve("S\n^\n^\n").String() != "2" || solve("S.\n^.\n").String() != "2" {
		panic("assertion failed")
	}
	source, err := os.ReadFile("../input.txt")
	if err != nil {
		panic(err)
	}
	fmt.Printf("Go: %s\n", solve(string(source)))
}
