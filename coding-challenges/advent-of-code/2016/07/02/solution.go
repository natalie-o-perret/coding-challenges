package main

import (
	"fmt"
	"os"
	"regexp"
	"strconv"
	"strings"
)

func number(s string) int {
	n, e := strconv.Atoi(s)
	if e != nil || n < 0 {
		panic("invalid number")
	}
	return n
}
func abs(n int) int {
	if n < 0 {
		return -n
	}
	return n
}
func solve(s string, part int) string {

	count := 0
	pattern := regexp.MustCompile(`^[a-z]+(\[[a-z]+\][a-z]+)*$`)
	for _, line := range strings.Split(strings.TrimSpace(s), "\n") {
		if !pattern.MatchString(line) {
			panic("invalid address")
		}
		chunks := strings.FieldsFunc(line, func(c rune) bool { return c == '[' || c == ']' })
		outside, inside := false, false
		abas := map[string]bool{}
		babs := map[string]bool{}
		for k, c := range chunks {
			for i := 0; i+3 < len(c); i++ {
				if c[i] == c[i+3] && c[i+1] == c[i+2] && c[i] != c[i+1] {
					if k%2 == 0 {
						outside = true
					} else {
						inside = true
					}
				}
			}
			for i := 0; i+2 < len(c); i++ {
				if c[i] == c[i+2] && c[i] != c[i+1] {
					if k%2 == 0 {
						abas[c[i:i+3]] = true
					} else {
						babs[string([]byte{c[i+1], c[i], c[i+1]})] = true
					}
				}
			}
		}
		ok := outside && !inside
		if part == 2 {
			ok = false
			for a := range abas {
				if babs[a] {
					ok = true
				}
			}
		}
		if ok {
			count++
		}
	}
	return strconv.Itoa(count)

}

func main() {
	expected := []string{"2", "3"}
	if solve("abba[mnop]qrst\nabcd[bddb]xyyx\naaaa[qwer]tyui\nioxxoj[asdfgh]zxcvbn\naba[bab]xyz\nxyx[xyx]xyx\naaa[kek]eke\nzazbz[bzb]cdb", 2) != expected[2-1] {
		panic("sample")
	}
	b, e := os.ReadFile("../input.txt")
	if e != nil {
		panic(e)
	}
	fmt.Println("Go: " + solve(string(b), 2))
}
