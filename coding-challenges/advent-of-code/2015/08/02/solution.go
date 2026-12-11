package main

import (
	"fmt"
	"os"
	"strings"
)

func encodingOverhead(literal string) int {
	return 2 + strings.Count(literal, `"`) + strings.Count(literal, `\`)
}

func main() {
	sample := 0
	for _, line := range []string{`""`, `"abc"`, `"aaa\"aaa"`, `"\x27"`} {
		sample += encodingOverhead(line)
	}
	if sample != 19 || encodingOverhead(`"\\"`) != 6 || encodingOverhead("\"e\u0301🙂\"") != 4 || encodingOverhead("") != 2 {
		panic("encoding assertion failed")
	}
	input, err := os.ReadFile("../input.txt")
	if err != nil {
		panic(err)
	}
	answer := 0
	for _, line := range strings.Split(strings.TrimSuffix(string(input), "\n"), "\n") {
		if len(input) == 0 {
			break
		}
		answer += encodingOverhead(strings.TrimSuffix(line, "\r"))
	}
	fmt.Printf("Go: %d\n", answer)
}
