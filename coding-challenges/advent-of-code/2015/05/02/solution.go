package main

import (
	"fmt"
	"os"
	"path/filepath"
	"runtime"
	"strings"
)

func isNice(s string) bool {
	hasRepeat := false
	for i := 0; i < len(s); i++ {
		if s[i] < 'a' || s[i] > 'z' {
			panic(fmt.Sprintf("invalid letter %q", s[i]))
		}
		if i >= 2 && s[i] == s[i-2] {
			hasRepeat = true
		}
	}
	if !hasRepeat {
		return false
	}
	for i := 0; i+1 < len(s); i++ {
		if strings.Contains(s[i+2:], s[i:i+2]) {
			return true
		}
	}
	return false
}

func main() {
	if !isNice("qjhvhtzxzqqjkmpb") {
		panic("Test failed: isNice(\"qjhvhtzxzqqjkmpb\") != true")
	}
	if !isNice("xxyxx") {
		panic("Test failed: isNice(\"xxyxx\") != true")
	}
	if isNice("uurcxstgmygtbstg") {
		panic("Test failed: isNice(\"uurcxstgmygtbstg\") != false")
	}
	if isNice("ieodomkazucvgmuy") {
		panic("Test failed: isNice(\"ieodomkazucvgmuy\") != false")
	}
	if isNice("") || isNice("a") || isNice("aa") || isNice("aaa") {
		panic("Test failed: short or overlapping pairs")
	}
	if !isNice("aaaa") || !isNice("abab") {
		panic("Test failed: non-overlapping pairs")
	}

	_, filename, _, ok := runtime.Caller(0)
	if !ok {
		panic("cannot locate solution.go")
	}
	dir := filepath.Dir(filename)
	inputPath := filepath.Join(dir, "..", "input.txt")
	content, err := os.ReadFile(inputPath)
	if err != nil {
		panic(err)
	}

	count := 0
	for line := range strings.Lines(string(content)) {
		line = strings.TrimSuffix(strings.TrimSuffix(line, "\n"), "\r")
		if isNice(line) {
			count++
		}
	}

	fmt.Printf("Go: %d\n", count)
}
