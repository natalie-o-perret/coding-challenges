package main

import (
	"fmt"
	"os"
	"regexp"
	"strings"
)

type rule struct{ left, right string }

var moleculePattern = regexp.MustCompile(`^[A-Za-z0-9]+$`)

func parse(text string) ([]rule, string) {
	sections := strings.Split(strings.ReplaceAll(strings.TrimSpace(text), "\r\n", "\n"), "\n\n")
	if len(sections) != 2 || !moleculePattern.MatchString(sections[1]) {
		panic("Expected rules, a blank line, and one molecule")
	}
	var rules []rule
	for _, line := range strings.Split(sections[0], "\n") {
		sides := strings.Split(line, " => ")
		if len(sides) != 2 || !moleculePattern.MatchString(sides[0]) || !moleculePattern.MatchString(sides[1]) {
			panic("Invalid replacement rule")
		}
		rules = append(rules, rule{sides[0], sides[1]})
	}
	return rules, sections[1]
}

func solve(text string) int {
	rules, target := parse(text)
	results := map[string]bool{}
	for _, r := range rules {
		for i := 0; i+len(r.left) <= len(target); i++ {
			if strings.HasPrefix(target[i:], r.left) {
				results[target[:i]+r.right+target[i+len(r.left):]] = true
			}
		}
	}
	return len(results)
}
func check(ok bool) {
	if !ok {
		panic("Self-check failed")
	}
}
func main() {
	sample := "H => HO\nH => OH\nO => HH\ne => H\ne => O\n\n"
	check(solve(sample+"HOH") == 4 && solve(sample+"HOHOHO") == 7)
	check(solve("H => OO\n\nH2O") == 1 && solve("e => He\nH => HO\n\nHOe") == 2)
	check(solve("H => O\n\nHeH") == 2 && solve("AA => B\n\nAAA") == 2)
	check(solve("H => H\nH => H\n\nHH") == 1)
	input, err := os.ReadFile("../input.txt")
	if err != nil {
		panic(err)
	}
	fmt.Printf("Go: %d\n", solve(string(input)))
}
