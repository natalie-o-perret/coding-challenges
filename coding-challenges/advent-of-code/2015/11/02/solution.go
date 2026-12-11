package main

import (
	"fmt"
	"os"
	"strings"
)

func hasTwoPairs(password []byte) bool {
	pairs := map[byte]bool{}
	for i := 0; i+1 < len(password); i++ {
		if password[i] == password[i+1] {
			pairs[password[i]] = true
			i++
		}
	}
	return len(pairs) >= 2
}

func valid(password []byte) bool {
	straight := false
	for i, c := range password {
		if strings.ContainsRune("iol", rune(c)) {
			return false
		}
		if i >= 2 && password[i-2]+1 == password[i-1] && password[i-1]+1 == c {
			straight = true
		}
	}
	return straight && hasTwoPairs(password)
}

func increment(password []byte) {
	i := len(password) - 1
	for i >= 0 && password[i] == 'z' {
		password[i] = 'a'
		i--
	}
	if i < 0 {
		panic("No next eight-letter password")
	}
	password[i]++
	for i, c := range password {
		if strings.ContainsRune("iol", rune(c)) {
			password[i]++
			for j := i + 1; j < len(password); j++ {
				password[j] = 'a'
			}
			break
		}
	}
}

func nextPassword(password string) string {
	if len(password) != 8 {
		panic("Expected eight lowercase ASCII letters")
	}
	for _, c := range password {
		if c < 'a' || c > 'z' {
			panic("Expected eight lowercase ASCII letters")
		}
	}
	candidate := []byte(password)
	for {
		increment(candidate)
		if valid(candidate) {
			return string(candidate)
		}
	}
}

func main() {
	if hasTwoPairs([]byte("aaaa")) || valid([]byte("abcaaaaa")) || valid([]byte("hijklmmn")) ||
		nextPassword("abcdefgh") != "abcdffaa" || nextPassword("abcdffaa") != "abcdffbb" ||
		nextPassword("ghijklmn") != "ghjaabcc" {
		panic("Password self-check failed")
	}
	input, err := os.ReadFile("../input.txt")
	if err != nil {
		panic(err)
	}
	fmt.Printf("Go: %s\n", nextPassword(nextPassword(strings.TrimSpace(string(input)))))
}
