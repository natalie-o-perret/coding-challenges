package solver

import (
	"regexp"
	"sort"
	"strconv"
	"strings"
)

var foodPattern = regexp.MustCompile(`^([a-z]+(?: [a-z]+)*) \(contains ([a-z]+(?:, [a-z]+)*)\)$`)

func Solve(source string, part int) string {
	foods := [][]string{}
	candidates := map[string]map[string]bool{}
	for _, line := range strings.Split(strings.TrimRight(strings.ReplaceAll(source, "\r\n", "\n"), "\n"), "\n") {
		m := foodPattern.FindStringSubmatch(line)
		if m == nil {
			panic("Invalid food")
		}
		ingredients := strings.Split(m[1], " ")
		allergens := strings.Split(m[2], ", ")
		set := map[string]bool{}
		seen := map[string]bool{}
		for _, s := range ingredients {
			if set[s] {
				panic("Duplicate ingredient")
			}
			set[s] = true
		}
		for _, a := range allergens {
			if seen[a] {
				panic("Duplicate allergen")
			}
			seen[a] = true
			if old, ok := candidates[a]; ok {
				for i := range old {
					if !set[i] {
						delete(old, i)
					}
				}
			} else {
				copy := map[string]bool{}
				for i := range set {
					copy[i] = true
				}
				candidates[a] = copy
			}
		}
		foods = append(foods, ingredients)
	}
	var solutions []map[string]string
	mapping := map[string]string{}
	used := map[string]bool{}
	var search func()
	search = func() {
		if len(mapping) == len(candidates) {
			copy := map[string]string{}
			for a, i := range mapping {
				copy[a] = i
			}
			solutions = append(solutions, copy)
			return
		}
		chosen := ""
		var options []string
		for a, c := range candidates {
			if _, ok := mapping[a]; ok {
				continue
			}
			values := []string{}
			for i := range c {
				if !used[i] {
					values = append(values, i)
				}
			}
			if chosen == "" || len(values) < len(options) {
				chosen = a
				options = values
			}
		}
		for _, i := range options {
			mapping[chosen] = i
			used[i] = true
			search()
			delete(mapping, chosen)
			delete(used, i)
			if len(solutions) > 1 {
				return
			}
		}
	}
	search()
	if len(solutions) != 1 {
		panic("Allergen bijection missing or ambiguous")
	}
	mapping = solutions[0]
	if part == 2 {
		keys := []string{}
		for a := range mapping {
			keys = append(keys, a)
		}
		sort.Strings(keys)
		answer := []string{}
		for _, a := range keys {
			answer = append(answer, mapping[a])
		}
		return strings.Join(answer, ",")
	}
	dangerous := map[string]bool{}
	for _, i := range mapping {
		dangerous[i] = true
	}
	answer := 0
	for _, food := range foods {
		for _, i := range food {
			if !dangerous[i] {
				answer++
			}
		}
	}
	return strconv.Itoa(answer)
}
func Check() {
	text := "mxmxvkd kfcds sqjhc nhms (contains dairy, fish)\ntrh fvjkl sbzzf mxmxvkd (contains dairy)\nsqjhc fvjkl (contains soy)\nsqjhc mxmxvkd sbzzf (contains fish)"
	if Solve(text, 1) != "5" || Solve(text, 2) != "mxmxvkd,sqjhc,fvjkl" {
		panic("Self-check failed")
	}
}
