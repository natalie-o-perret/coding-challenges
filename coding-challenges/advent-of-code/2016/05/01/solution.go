package main

import (
	"fmt"
	aoc2016 "github.com/natalie-o-perret/coding-challenges/advent-of-code/2016/common"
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

	door := strings.TrimSpace(s)
	if door == "" || strings.ContainsAny(door, " \t\r\n") {
		panic("invalid door id")
	}
	return password(door, part, 5, 8)

}
func password(door string, part, zeros, size int) string {
	out := make([]byte, size)
	filled := 0
	for index := 0; filled < size; index++ {
		h := aoc2016.Md5(door + strconv.Itoa(index))
		if !strings.HasPrefix(h, strings.Repeat("0", zeros)) {
			continue
		}
		if part == 1 {
			out[filled] = h[zeros]
			filled++
		} else {
			p := int(h[zeros]) - int('0')
			if p >= 0 && p < size && out[p] == 0 {
				out[p] = h[zeros+1]
				filled++
			}
		}
	}
	return string(out)
}
func main() {
	if password("abc", 1, 1, 2) != "89" || password("abc", 2, 1, 2) != "30" {
		panic("password sample")
	}
	b, e := os.ReadFile("../input.txt")
	if e != nil {
		panic(e)
	}
	fmt.Println("Go: " + solve(string(b), 1))
}
