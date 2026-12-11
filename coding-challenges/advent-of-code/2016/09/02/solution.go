package main

import (
	"fmt"
	"os"
	"path/filepath"
	"strconv"
	"strings"
	"unicode"
)

func solve(source string, recursive bool) int64 {
	text := strings.Map(func(c rune) rune {
		if unicode.IsSpace(c) {
			return -1
		}
		return c
	}, source)
	var length func(string) int64
	length = func(s string) int64 {
		var total int64
		for i := 0; i < len(s); {
			if s[i] != '(' {
				total++
				i++
				continue
			}
			offset := strings.IndexByte(s[i:], ')')
			if offset < 0 {
				panic("Invalid marker")
			}
			close := i + offset
			fields := strings.Split(s[i+1:close], "x")
			if len(fields) != 2 {
				panic("Invalid marker")
			}
			size, e := strconv.Atoi(fields[0])
			if e != nil {
				panic(e)
			}
			count, e := strconv.ParseInt(fields[1], 10, 64)
			if e != nil {
				panic(e)
			}
			next := close + 1 + size
			if size < 0 || count < 0 || next > len(s) {
				panic("Invalid marker")
			}
			n := int64(size)
			if recursive {
				n = length(s[close+1 : next])
			}
			total += count * n
			i = next
		}
		return total
	}
	return length(text)
}
func main() {
	if solve("X(8x2)(3x3)ABCY", false) != 18 || solve("X(8x2)(3x3)ABCY", true) != 20 {
		panic("Assertion failed")
	}
	input, e := os.ReadFile("../input.txt")
	if e != nil {
		panic(e)
	}
	cwd, e := os.Getwd()
	if e != nil {
		panic(e)
	}
	fmt.Println("Go:", solve(string(input), filepath.Base(cwd) == "02"))
}
