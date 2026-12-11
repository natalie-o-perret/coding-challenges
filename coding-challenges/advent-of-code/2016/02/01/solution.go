package main

import (
	"fmt"
	"os"
	"strconv"
	"strings"
)

func number(s string) int {
	n, e := strconv.Atoi(s)
	if e != nil || n < 0 {
		panic("invalid number")
	}
	return n
}
func abs(n int) int {
	if n < 0 {
		return -n
	}
	return n
}
func solve(s string, part int) string {

	board := []string{"123", "456", "789"}
	x, y := 1, 1
	if part == 2 {
		board = []string{"  1  ", " 234 ", "56789", " ABC ", "  D  "}
		x, y = 0, 2
	}
	var out strings.Builder
	for _, line := range strings.Split(strings.TrimSpace(s), "\n") {
		for _, c := range line {
			a, b := x, y
			switch c {
			case 'U':
				b--
			case 'D':
				b++
			case 'L':
				a--
			case 'R':
				a++
			default:
				panic("invalid direction")
			}
			if b >= 0 && b < len(board) && a >= 0 && a < len(board[b]) && board[b][a] != ' ' {
				x, y = a, b
			}
		}
		out.WriteByte(board[y][x])
	}
	return out.String()

}

func main() {
	expected := []string{"1985", "5DB3"}
	if solve("ULL\nRRDDD\nLURDL\nUUUUD", 1) != expected[1-1] {
		panic("sample")
	}
	b, e := os.ReadFile("../input.txt")
	if e != nil {
		panic(e)
	}
	fmt.Println("Go: " + solve(string(b), 1))
}
