package main

import (
	"fmt"
	"os"
	"strings"
)

func literalOverhead(literal string) (int, error) {
	if len(literal) < 2 || literal[0] != '"' || literal[len(literal)-1] != '"' {
		return 0, fmt.Errorf("expected a quoted literal")
	}
	hex := func(c byte) bool { return strings.ContainsRune("0123456789abcdefABCDEF", rune(c)) }
	overhead := 2
	for i := 1; i < len(literal)-1; {
		switch {
		case literal[i] == '"' || literal[i] < 32:
			return 0, fmt.Errorf("unescaped quote or control character")
		case literal[i] != '\\':
			i++
		case i+1 < len(literal)-1 && (literal[i+1] == '\\' || literal[i+1] == '"'):
			overhead++
			i += 2
		case i+3 < len(literal)-1 && literal[i+1] == 'x' && hex(literal[i+2]) && hex(literal[i+3]):
			overhead += 3
			i += 4
		default:
			return 0, fmt.Errorf("invalid escape")
		}
	}
	return overhead, nil
}

func main() {
	sum := 0
	for _, line := range []string{`""`, `"abc"`, `"aaa\"aaa"`, `"\x27"`} {
		value, err := literalOverhead(line)
		if err != nil {
			panic(err)
		}
		sum += value
	}
	if sum != 12 {
		panic("sample assertion failed")
	}
	for line, expected := range map[string]int{`"\\"`: 3, "\"e\u0301🙂\"": 2} {
		value, err := literalOverhead(line)
		if err != nil || value != expected {
			panic("literal assertion failed")
		}
	}
	for _, invalid := range []string{"", `"`, "abc", `"\q"`, `"\x0"`, `"\xgg"`, `"a"b"`, "\"\\\"", "\"\t\""} {
		if _, err := literalOverhead(invalid); err == nil {
			panic("accepted malformed literal")
		}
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
		value, err := literalOverhead(strings.TrimSuffix(line, "\r"))
		if err != nil {
			panic(err)
		}
		answer += value
	}
	fmt.Printf("Go: %d\n", answer)
}
