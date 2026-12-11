package main

import (
	"fmt"
	"os"
	"path/filepath"
	"regexp"
	"strconv"
	"strings"
)

func gcd(a, b int64) int64 {
	for b != 0 {
		a, b = b, a%b
	}
	return a
}
func solve(text string, extra bool) int64 {
	discs := [][2]int64{}
	pattern := regexp.MustCompile(`^Disc #(\d+) has (\d+) positions; at time=0, it is at position (\d+)\.$`)
	for i, line := range strings.Split(strings.TrimSpace(text), "\n") {
		m := pattern.FindStringSubmatch(strings.TrimSpace(line))
		if m == nil {
			panic("Invalid disc")
		}
		n := []int64{}
		for _, s := range m[1:] {
			v, e := strconv.ParseInt(s, 10, 64)
			if e != nil {
				panic(e)
			}
			n = append(n, v)
		}
		if n[0] != int64(i+1) || n[1] <= 0 || n[2] >= n[1] {
			panic("Invalid disc")
		}
		discs = append(discs, [2]int64{n[1], n[2]})
	}
	if extra {
		discs = append(discs, [2]int64{11, 0})
	}
	time, step := int64(0), int64(1)
	for i, disc := range discs {
		size, pos := disc[0], disc[1]
		d := gcd(step, size)
		if (time+int64(i)+1+pos)%d != 0 {
			panic("No solution")
		}
		for (time+int64(i)+1+pos)%size != 0 {
			time += step
		}
		step = step / d * size
	}
	return time
}
func main() {
	sample := "Disc #1 has 5 positions; at time=0, it is at position 4.\nDisc #2 has 2 positions; at time=0, it is at position 1."
	if solve(sample, false) != 5 || solve(sample, true) != 85 {
		panic("Assertion failed")
	}
	text, e := os.ReadFile("../input.txt")
	if e != nil {
		panic(e)
	}
	cwd, e := os.Getwd()
	if e != nil {
		panic(e)
	}
	fmt.Println("Go:", solve(string(text), filepath.Base(cwd) == "02"))
}
