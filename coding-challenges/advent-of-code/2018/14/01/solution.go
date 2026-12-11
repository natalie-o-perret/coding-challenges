package main

import (
	"fmt"
	"math"
	"os"
	"strconv"
	"strings"
)

func recipesAfter(count int) string {
	if count < 0 || count > math.MaxInt-10 {
		panic("invalid recipe count")
	}
	scores := []byte{3, 7}
	a, b := 0, 1
	for len(scores) < count+10 {
		total := scores[a] + scores[b]
		if total >= 10 {
			scores = append(scores, 1)
		}
		scores = append(scores, total%10)
		a = (a + int(scores[a]) + 1) % len(scores)
		b = (b + int(scores[b]) + 1) % len(scores)
	}
	answer := make([]byte, 10)
	for i := range answer {
		answer[i] = '0' + scores[count+i]
	}
	return string(answer)
}
func solve(source string) string {
	text := strings.TrimSpace(source)
	if text == "" {
		panic("expected digits")
	}
	for _, c := range text {
		if c < '0' || c > '9' {
			panic("expected digits")
		}
	}
	n, err := strconv.Atoi(text)
	if err != nil {
		panic(err)
	}
	return recipesAfter(n)
}
func main() {
	if recipesAfter(0) != "3710101245" || recipesAfter(9) != "5158916779" || recipesAfter(5) != "0124515891" || recipesAfter(2018) != "5941429882" {
		panic("recipe assertions")
	}
	input, err := os.ReadFile("../input.txt")
	if err != nil {
		panic(err)
	}
	fmt.Printf("Go: %s\n", solve(string(input)))
}
