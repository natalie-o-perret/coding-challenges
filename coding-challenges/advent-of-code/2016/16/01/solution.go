package main

import (
	"fmt"
	"os"
	"path/filepath"
	"strings"
)

func solve(text string, size int) string {
	seed := strings.TrimSpace(text)
	if len(seed) == 0 || size <= 0 {
		panic("Invalid seed or size")
	}
	for _, c := range seed {
		if c != '0' && c != '1' {
			panic("Invalid seed")
		}
	}
	lengths := []int{len(seed)}
	for lengths[len(lengths)-1] < size {
		lengths = append(lengths, 2*lengths[len(lengths)-1]+1)
	}
	var parity func(int, int) int
	parity = func(level, count int) int {
		if level == 0 {
			p := 0
			for i := 0; i < count; i++ {
				p ^= int(seed[i] - '0')
			}
			return p
		}
		n := lengths[level-1]
		if count <= n {
			return parity(level-1, count)
		}
		rest := count - n - 1
		return parity(level-1, n-rest) ^ (rest % 2)
	}
	block := size & -size
	answer := make([]byte, 0, size/block)
	flip := 0
	if block > 1 {
		flip = 1
	}
	for i := 0; i < size; i += block {
		answer = append(answer, byte('0'+(parity(len(lengths)-1, i)^parity(len(lengths)-1, i+block)^flip)))
	}
	return string(answer)
}
func main() {
	if solve("10000", 20) != "01100" || solve("1", 3) != "100" {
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
	size := 272
	if filepath.Base(cwd) == "02" {
		size = 35651584
	}
	fmt.Println("Go:", solve(string(text), size))
}
