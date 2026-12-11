package day03

import (
	"strconv"
	"strings"
)

func Solve(s string, p int) string {
	lines := strings.Fields(s)
	groups := [][]string{}
	if p == 1 {
		for _, l := range lines {
			if len(l)%2 != 0 {
				panic("rucksack")
			}
			groups = append(groups, []string{l[:len(l)/2], l[len(l)/2:]})
		}
	} else {
		if len(lines)%3 != 0 {
			panic("group")
		}
		for i := 0; i < len(lines); i += 3 {
			groups = append(groups, lines[i:i+3])
		}
	}
	total := 0
	for _, g := range groups {
		common := map[rune]bool{}
		for _, c := range g[0] {
			common[c] = true
		}
		for _, l := range g[1:] {
			for c := range common {
				if !strings.ContainsRune(l, c) {
					delete(common, c)
				}
			}
		}
		if len(common) != 1 {
			panic("common item")
		}
		for c := range common {
			if c >= 'a' && c <= 'z' {
				total += int(c-'a') + 1
			} else if c >= 'A' && c <= 'Z' {
				total += int(c-'A') + 27
			} else {
				panic("item")
			}
		}
	}
	return strconv.Itoa(total)
}
