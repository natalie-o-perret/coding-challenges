package main

import (
	"fmt"
	"os"
	"path/filepath"
	"runtime"
	"strings"
)

func isNice(s string) bool {
	vowels := 0
	hasDouble, hasForbidden := false, false
	for i := 0; i < len(s); i++ {
		char := s[i]
		if char < 'a' || char > 'z' {
			panic(fmt.Sprintf("invalid letter %q", char))
		}
		switch char {
		case 'a', 'e', 'i', 'o', 'u':
			vowels++
		}
		if i > 0 {
			hasDouble = hasDouble || char == s[i-1]
			switch s[i-1 : i+1] {
			case "ab", "cd", "pq", "xy":
				hasForbidden = true
			}
		}
	}
	return vowels >= 3 && hasDouble && !hasForbidden
}

func main() {
	if !isNice("ugknbfddgicrmopn") {
		panic("Test failed: isNice(\"ugknbfddgicrmopn\") != true")
	}
	if !isNice("aaa") {
		panic("Test failed: isNice(\"aaa\") != true")
	}
	if isNice("jchzalrnumimnmhp") {
		panic("Test failed: isNice(\"jchzalrnumimnmhp\") != false")
	}
	if isNice("haegwjzuvuyypxyu") {
		panic("Test failed: isNice(\"haegwjzuvuyypxyu\") != false")
	}
	if isNice("dvszwmarrgswjxmb") {
		panic("Test failed: isNice(\"dvszwmarrgswjxmb\") != false")
	}
	if isNice("") || isNice("a") || isNice("aa") {
		panic("Test failed: short strings")
	}

	_, filename, _, ok := runtime.Caller(0)
	if !ok {
		panic("cannot locate solution.go")
	}
	inputPath := filepath.Join(filepath.Dir(filename), "..", "input.txt")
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
