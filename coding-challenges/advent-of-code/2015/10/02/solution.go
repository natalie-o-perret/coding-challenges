package main

import (
	"fmt"
	"os"
	"strconv"
	"strings"
)

func validInput(text string) bool {
	if text == "" {
		return false
	}
	for i := 0; i < len(text); i++ {
		if text[i] < '0' || text[i] > '9' {
			return false
		}
	}
	return true
}

func lookAndSay(text string) string {
	var output strings.Builder
	output.Grow(len(text) * 2)
	for start := 0; start < len(text); {
		end := start + 1
		for end < len(text) && text[end] == text[start] {
			end++
		}
		output.WriteString(strconv.Itoa(end - start))
		output.WriteByte(text[start])
		start = end
	}
	return output.String()
}

func main() {
	for _, test := range [][2]string{
		{"1", "11"},
		{"11", "21"},
		{"21", "1211"},
		{"1211", "111221"},
		{"111221", "312211"},
		{"", ""},
		{"111111111111", "121"},
	} {
		if lookAndSay(test[0]) != test[1] {
			panic("look-and-say assertion failed")
		}
	}
	if !validInput("0123456789") || validInput("") || validInput("12x") || validInput("\u0661") {
		panic("input validation assertion failed")
	}

	input, err := os.ReadFile("../input.txt")
	if err != nil {
		panic(err)
	}
	sequence := strings.TrimSpace(string(input))
	if !validInput(sequence) {
		panic("Input must be non-empty ASCII decimal digits")
	}
	for range 50 {
		sequence = lookAndSay(sequence)
	}
	fmt.Printf("Go: %d\n", len(sequence))
}
