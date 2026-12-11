package main

import (
	"fmt"
	"os"
	"regexp"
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

	pixels := display(s, 50, 6)
	if part == 1 {
		n := 0
		for _, row := range pixels {
			for _, p := range row {
				if p {
					n++
				}
			}
		}
		return strconv.Itoa(n)
	}
	rows := []string{}
	for _, row := range pixels {
		b := make([]byte, len(row))
		for i, p := range row {
			b[i] = '.'
			if p {
				b[i] = '#'
			}
		}
		rows = append(rows, string(b))
	}
	return strings.Join(rows, "\n")

}
func display(s string, w, h int) [][]bool {
	p := make([][]bool, h)
	for y := range p {
		p[y] = make([]bool, w)
	}
	rect := regexp.MustCompile(`^rect ([0-9]+)x([0-9]+)$`)
	rotate := regexp.MustCompile(`^rotate (row y|column x)=([0-9]+) by ([0-9]+)$`)
	for _, line := range strings.Split(strings.TrimSpace(s), "\n") {
		if m := rect.FindStringSubmatch(line); m != nil {
			a, b := number(m[1]), number(m[2])
			if a > w || b > h {
				panic("rectangle bounds")
			}
			for y := 0; y < b; y++ {
				for x := 0; x < a; x++ {
					p[y][x] = true
				}
			}
		} else if m := rotate.FindStringSubmatch(line); m != nil {
			a, b := number(m[2]), number(m[3])
			if m[1] == "row y" {
				if a >= h {
					panic("row bounds")
				}
				old := append([]bool{}, p[a]...)
				for x := 0; x < w; x++ {
					p[a][(x+b)%w] = old[x]
				}
			} else {
				if a >= w {
					panic("column bounds")
				}
				old := make([]bool, h)
				for y := 0; y < h; y++ {
					old[y] = p[y][a]
				}
				for y := 0; y < h; y++ {
					p[(y+b)%h][a] = old[y]
				}
			}
		} else {
			panic("invalid instruction")
		}
	}
	return p
}
func main() {
	expected := []string{"6", "....#.#...........................................\n#.#...............................................\n.#................................................\n.#................................................\n..................................................\n.................................................."}
	if solve("rect 3x2\nrotate column x=1 by 1\nrotate row y=0 by 4\nrotate column x=1 by 1", 2) != expected[2-1] {
		panic("sample")
	}
	small := display("rect 3x2\nrotate column x=1 by 1\nrotate row y=0 by 4\nrotate column x=1 by 1", 7, 3)
	for y, row := range []string{".#..#.#", "#.#....", ".#....."} {
		for x, c := range row {
			if small[y][x] != (c == '#') {
				panic("small display")
			}
		}
	}
	b, e := os.ReadFile("../input.txt")
	if e != nil {
		panic(e)
	}
	fmt.Println("Go: " + solve(string(b), 2))
}
