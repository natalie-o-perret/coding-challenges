package main

import (
	"fmt"
	"os"
	"regexp"
	"strconv"
	"strings"
)

var patterns = []*regexp.Regexp{
	regexp.MustCompile(`^swap position ([0-9]+) with position ([0-9]+)$`),
	regexp.MustCompile(`^swap letter (.) with letter (.)$`),
	regexp.MustCompile(`^rotate (left|right) ([0-9]+) steps?$`),
	regexp.MustCompile(`^rotate based on position of letter (.)$`),
	regexp.MustCompile(`^reverse positions ([0-9]+) through ([0-9]+)$`),
	regexp.MustCompile(`^move position ([0-9]+) to position ([0-9]+)$`),
}

func rotate(s string, n int) string {
	n = (n%len(s) + len(s)) % len(s)
	return s[len(s)-n:] + s[:len(s)-n]
}
func apply(s, line string, inverse bool) (string, error) {
	index := func(v string) int {
		i, e := strconv.Atoi(v)
		if e != nil || i < 0 || i >= len(s) {
			panic("Index out of bounds")
		}
		return i
	}
	for kind, p := range patterns {
		m := p.FindStringSubmatch(line)
		if m == nil {
			continue
		}
		c := []byte(s)
		switch kind {
		case 0:
			a, b := index(m[1]), index(m[2])
			c[a], c[b] = c[b], c[a]
		case 1:
			if len(m[1]) != 1 || len(m[2]) != 1 || !strings.Contains(s, m[1]) || !strings.Contains(s, m[2]) {
				return "", fmt.Errorf("unknown letter")
			}
			for i, v := range c {
				if v == m[1][0] {
					c[i] = m[2][0]
				} else if v == m[2][0] {
					c[i] = m[1][0]
				}
			}
		case 2:
			n, e := strconv.Atoi(m[2])
			if e != nil {
				return "", e
			}
			n %= len(s)
			if m[1] == "left" {
				n = -n
			}
			if inverse {
				n = -n
			}
			return rotate(s, n), nil
		case 3:
			if len(m[1]) != 1 || !strings.Contains(s, m[1]) {
				return "", fmt.Errorf("unknown letter")
			}
			if inverse {
				candidates := map[string]bool{}
				for i := 0; i < len(s); i++ {
					p := rotate(s, i)
					v, e := apply(p, line, false)
					if e == nil && v == s {
						candidates[p] = true
					}
				}
				if len(candidates) != 1 {
					return "", fmt.Errorf("ambiguous or impossible rotate inversion")
				}
				for p := range candidates {
					return p, nil
				}
			}
			i := strings.Index(s, m[1])
			n := 1 + i
			if i >= 4 {
				n++
			}
			return rotate(s, n), nil
		case 4:
			a, b := index(m[1]), index(m[2])
			if a > b {
				return "", fmt.Errorf("reversed bounds")
			}
			for a < b {
				c[a], c[b] = c[b], c[a]
				a++
				b--
			}
		case 5:
			a, b := index(m[1]), index(m[2])
			if inverse {
				a, b = b, a
			}
			v := s[a : a+1]
			rest := s[:a] + s[a+1:]
			return rest[:b] + v + rest[b:], nil
		}
		return string(c), nil
	}
	return "", fmt.Errorf("invalid instruction")
}
func solve(source, password string, inverse bool) (string, error) {
	seen := map[byte]bool{}
	for _, c := range []byte(password) {
		if c > 127 || seen[c] {
			return "", fmt.Errorf("password requires distinct ASCII letters")
		}
		seen[c] = true
	}
	if password == "" {
		return "", fmt.Errorf("empty password")
	}
	lines := []string{}
	for _, line := range strings.Split(source, "\n") {
		if line = strings.TrimSpace(line); line != "" {
			lines = append(lines, line)
		}
	}
	for i := 0; i < len(lines); i++ {
		j := i
		if inverse {
			j = len(lines) - 1 - i
		}
		var e error
		password, e = apply(password, lines[j], inverse)
		if e != nil {
			return "", e
		}
	}
	return password, nil
}
func main() {
	s, e := solve("swap position 0 with position 7\nmove position 1 to position 6", "abcdefgh", false)
	if e != nil || s != "hcdefgba" {
		panic("sample")
	}
	op := "rotate based on position of letter d"
	s, e = solve(op, "abcdefgh", false)
	if e != nil {
		panic(e)
	}
	s, e = solve(op, s, true)
	if e != nil || s != "abcdefgh" {
		panic("inverse")
	}
	if _, e = solve("rotate based on position of letter a", "abcde", true); e == nil {
		panic("ambiguity")
	}
	input, e := os.ReadFile("../input.txt")
	if e != nil {
		panic(e)
	}
	s, e = solve(string(input), "abcdefgh", false)
	if e != nil {
		panic(e)
	}
	fmt.Println("Go: " + s)
}
