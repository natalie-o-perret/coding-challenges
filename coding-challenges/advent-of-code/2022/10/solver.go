package day10

import (
	"strconv"
	"strings"
)

func Solve(s string, p int) string {
	x, cycle, signal := 1, 0, 0
	pixels := []byte{}
	for _, l := range strings.Split(strings.TrimSpace(s), "\n") {
		w := strings.Fields(l)
		duration, delta := 1, 0
		if len(w) == 2 && w[0] == "addx" {
			duration = 2
			var e error
			delta, e = strconv.Atoi(w[1])
			if e != nil {
				panic(e)
			}
		} else if len(w) != 1 || w[0] != "noop" {
			panic("instruction")
		}
		for i := 0; i < duration; i++ {
			if cycle > 0 && cycle%40 == 0 {
				pixels = append(pixels, '\n')
			}
			c := byte('.')
			if cycle%40 >= x-1 && cycle%40 <= x+1 {
				c = '#'
			}
			pixels = append(pixels, c)
			cycle++
			if cycle <= 220 && (cycle-20)%40 == 0 {
				signal += cycle * x
			}
		}
		x += delta
	}
	if p == 1 {
		return strconv.Itoa(signal)
	}
	return string(pixels)
}
