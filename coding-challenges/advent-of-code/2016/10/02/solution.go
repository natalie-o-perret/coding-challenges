package main

import (
	"fmt"
	"os"
	"path/filepath"
	"strconv"
	"strings"
)

type dest struct {
	kind string
	id   int
}

func solve(text string, wl, wh int64) (int, map[int]int64) {
	number := func(s string) int64 {
		v, e := strconv.ParseInt(s, 10, 64)
		if e != nil || v < 0 {
			panic("Invalid number")
		}
		return v
	}
	rules := map[int][2]dest{}
	initial := [][2]int64{}
	for _, line := range strings.Split(strings.TrimSpace(text), "\n") {
		f := strings.Fields(line)
		if len(f) == 6 && f[0] == "value" && f[2] == "goes" && f[3] == "to" && f[4] == "bot" {
			initial = append(initial, [2]int64{number(f[5]), number(f[1])})
		} else if len(f) == 12 && f[0] == "bot" && f[2] == "gives" && f[3] == "low" && f[4] == "to" && f[7] == "and" && f[8] == "high" && f[9] == "to" && (f[5] == "bot" || f[5] == "output") && (f[10] == "bot" || f[10] == "output") {
			id := int(number(f[1]))
			if _, ok := rules[id]; ok {
				panic("Duplicate rule")
			}
			rules[id] = [2]dest{{f[5], int(number(f[6]))}, {f[10], int(number(f[11]))}}
		} else {
			panic("Invalid bot instruction")
		}
	}
	bots := map[int][]int64{}
	outputs := map[int]int64{}
	queue := []int{}
	give := func(d dest, v int64) {
		if d.kind == "output" {
			if _, ok := outputs[d.id]; ok {
				panic("Duplicate output")
			}
			outputs[d.id] = v
		} else {
			bots[d.id] = append(bots[d.id], v)
			if len(bots[d.id]) == 2 {
				queue = append(queue, d.id)
			}
		}
	}
	for _, p := range initial {
		give(dest{"bot", int(p[0])}, p[1])
	}
	compare := -1
	for head := 0; head < len(queue); head++ {
		b := queue[head]
		chips := bots[b]
		if len(chips) != 2 {
			panic("Bot capacity exceeded")
		}
		low, high := chips[0], chips[1]
		if low > high {
			low, high = high, low
		}
		bots[b] = nil
		if low == wl && high == wh {
			compare = b
		}
		r, ok := rules[b]
		if !ok {
			panic("Missing rule")
		}
		give(r[0], low)
		give(r[1], high)
	}
	return compare, outputs
}
func main() {
	sample := "value 5 goes to bot 2\nbot 2 gives low to bot 1 and high to bot 0\nvalue 3 goes to bot 1\nbot 1 gives low to output 1 and high to bot 0\nbot 0 gives low to output 2 and high to output 0\nvalue 2 goes to bot 2"
	c, o := solve(sample, 2, 5)
	if c != 2 || o[0]*o[1]*o[2] != 30 {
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
	c, o = solve(string(text), 17, 61)
	answer := int64(c)
	if filepath.Base(cwd) == "02" {
		answer = 1
		for i := 0; i < 3; i++ {
			v, ok := o[i]
			if !ok {
				panic("Missing output")
			}
			answer *= v
		}
	} else if c < 0 {
		panic("No matching comparison")
	}
	fmt.Println("Go:", answer)
}
