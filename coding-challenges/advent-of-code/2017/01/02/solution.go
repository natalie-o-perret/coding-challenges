package main

import (
	"fmt"
	"os"
	"strconv"
	"strings"
)

func solve(source string, part int) string {
	s := strings.TrimSpace(source)
	if len(s) == 0 || (part == 2 && len(s)%2 != 0) {
		panic("invalid digits")
	}
	step := 1
	if part == 2 {
		step = len(s) / 2
	}
	answer := int64(0)
	for i, c := range []byte(s) {
		if c < '0' || c > '9' {
			panic("invalid digit")
		}
		if c == s[(i+step)%len(s)] {
			answer += int64(c - '0')
		}
	}
	return strconv.FormatInt(answer, 10)
}
func main() {
	if solve("1212", 2) != "6" {
		panic("edge case failed")
	}
	if solve("1111", 2) != "4" {
		panic("edge case failed")
	}
	if solve("1122", 2) != "0" {
		panic("sample failed")
	}
	data, err := os.ReadFile("../input.txt")
	if err != nil {
		panic(err)
	}
	fmt.Println("Go:", solve(string(data), 2))
}
