package main

import (
	"fmt"
	"os"
	"strings"
)

func solve(source string) int {
	polymer := []byte(strings.TrimSpace(source))
	for _, c := range polymer {
		if !(c >= 'a' && c <= 'z' || c >= 'A' && c <= 'Z') {
			panic("Expected ASCII letters")
		}
	}
	best := len(polymer)
	for skip := byte('a'); skip <= 'z'; skip++ {
		stack := []byte{}
		for _, c := range polymer {
			if c|32 == skip {
				continue
			}
			if len(stack) > 0 && stack[len(stack)-1]^c == 32 {
				stack = stack[:len(stack)-1]
			} else {
				stack = append(stack, c)
			}
		}
		if len(stack) < best {
			best = len(stack)
		}
	}
	return best
}
func main() {
	if solve("dabAcCaCBAcCcaDA") != 4 || solve("abBA") != 0 || solve("aabAAB") != 0 {
		panic("assertion")
	}
	b, e := os.ReadFile("../input.txt")
	if e != nil {
		panic(e)
	}
	fmt.Println("Go:", solve(string(b)))
}
