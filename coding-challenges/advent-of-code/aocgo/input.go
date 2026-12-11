package aocgo

import (
	"fmt"
	"strings"
)

type Input string

// Lines parses LF or CRLF lines, preserving blank lines but not a final newline.
func (input Input) Lines[T any](parse func(string) (T, error)) ([]T, error) {
	var values []T
	lineNumber := 0
	for line := range strings.Lines(string(input)) {
		lineNumber++
		line = strings.TrimSuffix(strings.TrimSuffix(line, "\n"), "\r")
		value, err := parse(line)
		if err != nil {
			return nil, fmt.Errorf("line %d: %w", lineNumber, err)
		}
		values = append(values, value)
	}
	return values, nil
}
