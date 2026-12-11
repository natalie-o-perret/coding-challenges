package main

import (
	"fmt"
	"os"
	"sort"
	"strconv"
	"strings"
)

func solve(source string, part int) string {
	total := 0
	for _, line := range strings.Split(strings.TrimSpace(source), "\n") {
		seen := map[string]bool{}
		valid := true
		for _, word := range strings.Fields(line) {
			if part == 2 {
				letters := []rune(word)
				sort.Slice(letters, func(i, j int) bool { return letters[i] < letters[j] })
				word = string(letters)
			}
			if seen[word] {
				valid = false
			}
			seen[word] = true
		}
		if valid {
			total++
		}
	}
	return strconv.Itoa(total)
}
func main() {
	if solve("abc bca\nfoo bar\nx x\nabc cab bca", 1) != "3" {
		panic("edge case failed")
	}
	if solve("aa bb cc dd ee\naa bb cc dd aa\naa bb cc dd aaa\nabc bca", 1) != "3" {
		panic("sample failed")
	}
	data, err := os.ReadFile("../input.txt")
	if err != nil {
		panic(err)
	}
	fmt.Println("Go:", solve(string(data), 1))
}
