package main

import (
	"fmt"
	"os"
	"strings"
)

func solve(source string) string {
	type signature struct {
		position int
		common   string
	}
	seen := map[signature]byte{}
	identifiers := strings.Fields(source)
	for _, identifier := range identifiers {
		for _, c := range []byte(identifier) {
			if c < 'a' || c > 'z' {
				panic("invalid ID")
			}
		}
	}
	for _, identifier := range identifiers {
		for i := 0; i < len(identifier); i++ {
			common := identifier[:i] + identifier[i+1:]
			key := signature{i, common}
			if old, ok := seen[key]; ok && old != identifier[i] {
				return common
			}
			seen[key] = identifier[i]
		}
	}
	panic("no pair differs at exactly one position")
}

func main() {
	if solve("abcde fghij klmno pqrst fguij axcye wvxyz") != "fgij" || solve("abc abc axc") != "ac" || solve("ab ba abc fghij fguij") != "fgij" {
		panic("assertion failed")
	}
	input, err := os.ReadFile("../input.txt")
	if err != nil {
		panic(err)
	}
	fmt.Println("Go:", solve(string(input)))
}
