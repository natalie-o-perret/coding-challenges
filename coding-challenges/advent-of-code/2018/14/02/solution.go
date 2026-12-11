package main

import (
	"bytes"
	"fmt"
	"os"
	"strings"
)

func recipesBefore(text string) int {
	if text == "" {
		panic("expected digits")
	}
	target := []byte(text)
	for i, c := range target {
		if c < '0' || c > '9' {
			panic("expected digits")
		}
		target[i] = c - '0'
	}
	scores := []byte{3, 7}
	a, b := 0, 1
	if index := bytes.Index(scores, target); index >= 0 {
		return index
	}
	for {
		total := scores[a] + scores[b]
		if total >= 10 {
			scores = append(scores, 1)
			if bytes.HasSuffix(scores, target) {
				return len(scores) - len(target)
			}
		}
		scores = append(scores, total%10)
		if bytes.HasSuffix(scores, target) {
			return len(scores) - len(target)
		}
		a = (a + int(scores[a]) + 1) % len(scores)
		b = (b + int(scores[b]) + 1) % len(scores)
	}
}
func solve(source string) int { return recipesBefore(strings.TrimSpace(source)) }
func main() {
	for text, expected := range map[string]int{"3": 0, "7": 1, "37": 0, "1": 2, "10": 2, "51589": 9, "01245": 5, "59414": 2018} {
		if solve(text) != expected {
			panic("recipe assertion")
		}
	}
	input, err := os.ReadFile("../input.txt")
	if err != nil {
		panic(err)
	}
	fmt.Printf("Go: %d\n", solve(string(input)))
}
