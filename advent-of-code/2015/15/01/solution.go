package main

import (
	"fmt"
	"os"
	"regexp"
	"strconv"
	"strings"
)

type ingredient [5]int64

func parse(source string) []ingredient {
	pattern := regexp.MustCompile(`^\S+: capacity (-?\d+), durability (-?\d+), flavor (-?\d+), texture (-?\d+), calories (-?\d+)$`)
	var ingredients []ingredient
	for _, line := range strings.Split(source, "\n") {
		if strings.TrimSpace(line) == "" {
			continue
		}
		match := pattern.FindStringSubmatch(strings.TrimSpace(line))
		if match == nil {
			panic("Invalid ingredient")
		}
		var values ingredient
		for i := range values {
			value, err := strconv.ParseInt(match[i+1], 10, 64)
			if err != nil {
				panic(err)
			}
			values[i] = value
		}
		ingredients = append(ingredients, values)
	}
	return ingredients
}

func search(ingredients []ingredient, remaining int64, totals ingredient, requireCalories bool) int64 {
	if len(ingredients) == 1 {
		for i := range totals {
			totals[i] += remaining * ingredients[0][i]
		}
		if requireCalories && totals[4] != 500 {
			return 0
		}
		score := int64(1)
		for _, total := range totals[:4] {
			score *= max(0, total)
		}
		return score
	}
	var best int64
	for amount := int64(0); amount <= remaining; amount++ {
		combined := totals
		for i := range combined {
			combined[i] += amount * ingredients[0][i]
		}
		best = max(best, search(ingredients[1:], remaining-amount, combined, requireCalories))
	}
	return best
}

func bestScore(ingredients []ingredient, requireCalories bool) (int64, error) {
	if len(ingredients) == 0 {
		return 0, fmt.Errorf("empty ingredients")
	}
	return search(ingredients, 100, ingredient{}, requireCalories), nil
}

func main() {
	sample := parse("Butterscotch: capacity -1, durability -2, flavor 6, texture 3, calories 8\nCinnamon: capacity 2, durability 3, flavor -2, texture -1, calories 3")
	for _, test := range []struct {
		ingredients []ingredient
		constrained bool
		want        int64
	}{
		{sample, false, 62842880}, {sample, true, 57600000},
		{[]ingredient{{1, 1, 1, 1, 4}}, true, 0}, {[]ingredient{{1, 1, 1, 1, 4}}, false, 100000000},
	} {
		if got, err := bestScore(test.ingredients, test.constrained); err != nil || got != test.want {
			panic("Recipe assertion failed")
		}
	}
	for _, constrained := range []bool{false, true} {
		for _, test := range []struct {
			ingredients []ingredient
			want        int64
		}{
			{[]ingredient{{-1, -1, -1, -1, 5}, {1, 1, 1, 1, 5}}, 100000000},
			{[]ingredient{{1, 1, 1, 1, 5}, {1, 1, 1, 1, 5}, {1, 1, 1, 1, 5}}, 100000000},
			{[]ingredient{{-1, -1, 1, 1, 5}}, 0},
		} {
			if got, err := bestScore(test.ingredients, constrained); err != nil || got != test.want {
				panic("Recipe edge assertion failed")
			}
		}
	}
	if _, err := bestScore(nil, false); err == nil {
		panic("Empty ingredients accepted")
	}
	input, err := os.ReadFile("../input.txt")
	if err != nil {
		panic(err)
	}
	answer, err := bestScore(parse(string(input)), false)
	if err != nil {
		panic(err)
	}
	fmt.Printf("Go: %d\n", answer)
}
