package main

import (
	"fmt"
	aoc2016 "github.com/natalie-o-perret/coding-challenges/advent-of-code/2016/common"
	"os"
	"path/filepath"
	"strconv"
	"strings"
)

func solve(source string, rounds, needed int) int {
	salt := strings.TrimSpace(source)
	if salt == "" || rounds < 1 || needed < 1 {
		panic("Invalid parameters")
	}
	type hash struct{ triple, mask int }
	digest := func(index int) hash {
		value := salt + strconv.Itoa(index)
		for r := 0; r < rounds; r++ {
			value = aoc2016.Md5(value)
		}
		h := hash{-1, 0}
		for i := 0; i+2 < len(value); i++ {
			if value[i] != value[i+1] || value[i] != value[i+2] {
				continue
			}
			c := strings.IndexByte("0123456789abcdef", value[i])
			if h.triple < 0 {
				h.triple = c
			}
			if i+4 < len(value) && value[i] == value[i+3] && value[i] == value[i+4] {
				h.mask |= 1 << c
			}
		}
		return h
	}
	window := [1001]hash{}
	counts := [16]int{}
	add := func(mask, delta int) {
		for c := range counts {
			if mask&(1<<c) != 0 {
				counts[c] += delta
			}
		}
	}
	for i := range window {
		window[i] = digest(i)
		if i > 0 {
			add(window[i].mask, 1)
		}
	}
	found := 0
	for i := 0; ; i++ {
		h := window[i%1001]
		if h.triple >= 0 && counts[h.triple] > 0 {
			found++
			if found == needed {
				return i
			}
		}
		add(window[(i+1)%1001].mask, -1)
		window[i%1001] = digest(i + 1001)
		add(window[i%1001].mask, 1)
	}
}
func main() {
	if solve("abc", 1, 1) != 39 || solve("abc", 2017, 1) != 10 {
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
	rounds := 1
	if filepath.Base(cwd) == "02" {
		rounds = 2017
	}
	fmt.Println("Go:", solve(string(text), rounds, 64))
}
