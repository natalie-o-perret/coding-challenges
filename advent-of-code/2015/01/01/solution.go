package main

import (
	"fmt"
	"os"
	"path/filepath"
	"runtime"
	"strings"
)

func calculateFloor(source string) int {
	floor := 0
	for _, char := range source {
		switch char {
		case '(':
			floor++
		case ')':
			floor--
		default:
			panic(fmt.Sprintf("invalid instruction %q", char))
		}
	}
	return floor
}

func main() {
	if calculateFloor("") != 0 {
		panic("Test failed: empty input")
	}
	if calculateFloor("(())") != 0 {
		panic("Test failed: (())")
	}
	if calculateFloor("()()") != 0 {
		panic("Test failed: ()()")
	}
	if calculateFloor("(((") != 3 {
		panic("Test failed: (((")
	}
	if calculateFloor("(()(()(") != 3 {
		panic("Test failed: (()(()(")
	}
	if calculateFloor("))(((((") != 3 {
		panic("Test failed: ))(((((")
	}
	if calculateFloor("())") != -1 {
		panic("Test failed: ())")
	}
	if calculateFloor("))(") != -1 {
		panic("Test failed: ))(")
	}
	if calculateFloor(")))") != -3 {
		panic("Test failed: )))")
	}
	if calculateFloor(")())())") != -3 {
		panic("Test failed: )())())")
	}

	_, filename, _, ok := runtime.Caller(0)
	if !ok {
		panic("cannot locate solution.go")
	}
	scriptDir := filepath.Dir(filename)
	inputPath := filepath.Join(scriptDir, "..", "input.txt")
	input, err := os.ReadFile(inputPath)
	if err != nil {
		panic(err)
	}
	fmt.Printf("Go: %d\n", calculateFloor(strings.TrimSpace(string(input))))
}
