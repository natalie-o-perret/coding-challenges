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

	rows := strings.Split(strings.TrimSpace(s), "\n")
	width := len(rows[0])
	if width == 0 {
		panic("empty message")
	}
	for _, r := range rows {
		if len(r) != width {
			panic("ragged message")
		}
	}
	out := make([]byte, width)
	for j := 0; j < width; j++ {
		counts := [26]int{}
		for _, r := range rows {
			if r[j] < 'a' || r[j] > 'z' {
				panic("invalid letter")
			}
			counts[r[j]-'a']++
		}
		best := -1
		for c, n := range counts {
			if n > 0 && (best < 0 || part == 1 && n > counts[best] || part == 2 && n < counts[best]) {
				best = c
			}
		}
		out[j] = byte(best) + 'a'
	}
	return string(out)

}

func main() {
	expected := []string{"easter", "advent"}
	if solve("eedadn\ndrvtee\neandsr\nraavrd\natevrs\ntsrnev\nsdttsa\nrasrtv\nnssdts\nntnada\nsvetve\ntesnvt\nvntsnd\nvrdear\ndvrsen\nenarar", 2) != expected[2-1] {
		panic("sample")
	}
	b, e := os.ReadFile("../input.txt")
	if e != nil {
		panic(e)
	}
	fmt.Println("Go: " + solve(string(b), 2))
}
