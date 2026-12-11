package main

import (
	"fmt"
	"os"
	"strings"
)

func solve(source string) int {
	stack := []byte{}
	for _, c := range []byte(strings.TrimSpace(source)) {
		if !(c >= 'a' && c <= 'z' || c >= 'A' && c <= 'Z') {
			panic("Expected ASCII letters")
		}
		if len(stack) > 0 && stack[len(stack)-1]^c == 32 {
			stack = stack[:len(stack)-1]
		} else {
			stack = append(stack, c)
		}
	}
	return len(stack)
}
func main() {
	if solve("dabAcCaCBAcCcaDA") != 10 || solve("abBA") != 0 || solve("aabAAB") != 6 {
		panic("assertion")
	}
	b, e := os.ReadFile("../input.txt")
	if e != nil {
		panic(e)
	}
	fmt.Println("Go:", solve(string(b)))
}
