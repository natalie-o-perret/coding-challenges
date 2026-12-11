package main

import (
	"fmt"
	"os"
	"regexp"
	"strconv"
	"strings"
)

func solve(source string, ranged bool) (int, error) {
	target := map[string]int{"children": 3, "cats": 7, "samoyeds": 2, "pomeranians": 3, "akitas": 0, "vizslas": 0, "goldfish": 5, "trees": 3, "cars": 2, "perfumes": 1}
	suePattern := regexp.MustCompile(`^Sue ([0-9]+): (.+)$`)
	propertyPattern := regexp.MustCompile(`^([a-z]+): ([0-9]+)$`)
	answer, count := 0, 0
	for _, raw := range strings.Split(source, "\n") {
		line := strings.TrimSpace(raw)
		if line == "" {
			continue
		}
		m := suePattern.FindStringSubmatch(line)
		if m == nil {
			return 0, fmt.Errorf("invalid Sue")
		}
		id, err := strconv.Atoi(m[1])
		if err != nil {
			return 0, err
		}
		seen := map[string]bool{}
		matches := true
		for _, field := range strings.Split(m[2], ", ") {
			p := propertyPattern.FindStringSubmatch(field)
			if p == nil {
				return 0, fmt.Errorf("invalid property")
			}
			key := p[1]
			expected, known := target[key]
			if !known || seen[key] {
				return 0, fmt.Errorf("invalid property")
			}
			seen[key] = true
			value, err := strconv.Atoi(p[2])
			if err != nil {
				return 0, err
			}
			valid := value == expected
			if ranged && (key == "cats" || key == "trees") {
				valid = value > expected
			}
			if ranged && (key == "pomeranians" || key == "goldfish") {
				valid = value < expected
			}
			matches = matches && valid
		}
		if matches {
			answer = id
			count++
		}
	}
	if count != 1 {
		return 0, fmt.Errorf("expected exactly one matching Sue")
	}
	return answer, nil
}

func main() {
	sample := "Sue 1: cats: 7, trees: 3, pomeranians: 3\nSue 2: cats: 8, trees: 4, pomeranians: 2"
	for _, test := range []struct {
		input  string
		ranged bool
		want   int
	}{{sample, false, 1}, {sample, true, 2}, {"Sue 9: cars: 2", false, 9}} {
		got, err := solve(test.input, test.ranged)
		if err != nil || got != test.want {
			panic("self-check failed")
		}
	}
	for _, invalid := range []string{"", "Sue 1: cats: 0", "Sue 1: unknown: 0", "Sue 1: cars: 2\nSue 2: cars: 2"} {
		if _, err := solve(invalid, false); err == nil {
			panic("invalid input accepted")
		}
	}
	input, err := os.ReadFile("../input.txt")
	if err != nil {
		panic(err)
	}
	answer, err := solve(string(input), false)
	if err != nil {
		panic(err)
	}
	fmt.Printf("Go: %d\n", answer)
}
