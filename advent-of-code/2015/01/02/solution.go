package main

import (
	"fmt"
	"os"
	"path/filepath"
	"runtime"
	"strings"
)

func findBasementPosition(source string) int {
	if strings.Trim(source, "()") != "" {
		panic("instructions must contain only '(' and ')'")
	}
	floor := 0
	for position, char := range source {
		switch char {
		case '(':
			floor++
		case ')':
			floor--
		}

		if floor == -1 {
			return position + 1
		}
	}
	return 0
}

func main() {
	if findBasementPosition("") != 0 || findBasementPosition("(())") != 0 {
		panic("Test failed: basement not reached")
	}
	if findBasementPosition(")") != 1 {
		panic("Test failed: )")
	}
	if findBasementPosition("()())") != 5 {
		panic("Test failed: ()())")
	}

	_, filename, _, ok := runtime.Caller(0)
	if !ok {
		panic("cannot locate solution.go")
	}
	scriptDir := filepath.Dir(filename)
	inputPath := filepath.Join(scriptDir, "..", "input.txt")
	data, err := os.ReadFile(inputPath)
	if err != nil {
		panic(err)
	}
	fmt.Printf("Go: %d\n", findBasementPosition(strings.TrimSpace(string(data))))
}
