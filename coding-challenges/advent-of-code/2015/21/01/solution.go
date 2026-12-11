package main

import (
	"fmt"
	"os"
	"strconv"
	"strings"
)

func wins(hp, damage, armour int, boss [3]int) bool {
	hit, bossHit := max(1, damage-boss[2]), max(1, boss[1]-armour)
	return (boss[0]+hit-1)/hit <= (hp+bossHit-1)/bossHit
}

func solve(source string, losing bool) int {
	stats := map[string]int{}
	for _, line := range strings.Split(source, "\n") {
		if strings.TrimSpace(line) == "" {
			continue
		}
		key, value, ok := strings.Cut(line, ":")
		if !ok {
			panic("invalid boss stat")
		}
		n, err := strconv.Atoi(strings.TrimSpace(value))
		if err != nil {
			panic(err)
		}
		stats[strings.TrimSpace(key)] = n
	}
	boss := [3]int{}
	for i, key := range []string{"Hit Points", "Damage", "Armor"} {
		value, ok := stats[key]
		if !ok || value < 0 || (i == 0 && value == 0) {
			panic("invalid boss stats")
		}
		boss[i] = value
	}
	weapons := [][3]int{{8, 4, 0}, {10, 5, 0}, {25, 6, 0}, {40, 7, 0}, {74, 8, 0}}
	suits := [][3]int{{0, 0, 0}, {13, 0, 1}, {31, 0, 2}, {53, 0, 3}, {75, 0, 4}, {102, 0, 5}}
	rings := [][3]int{{0, 0, 0}, {25, 1, 0}, {50, 2, 0}, {100, 3, 0}, {20, 0, 1}, {40, 0, 2}, {80, 0, 3}}
	best := -1
	for _, w := range weapons {
		for _, a := range suits {
			for i, r := range rings {
				start := i + 1
				if i == 0 {
					start = 0
				}
				for j := start; j < len(rings); j++ {
					s := rings[j]
					if wins(100, w[1]+a[1]+r[1]+s[1], w[2]+a[2]+r[2]+s[2], boss) != losing {
						cost := w[0] + a[0] + r[0] + s[0]
						if best == -1 || (losing && cost > best) || (!losing && cost < best) {
							best = cost
						}
					}
				}
			}
		}
	}
	if best == -1 {
		panic("no matching loadout")
	}
	return best
}

func main() {
	fixture := "Hit Points: 104\nDamage: 8\nArmor: 1\n"
	if !wins(8, 5, 5, [3]int{12, 7, 2}) || !wins(100, 1, 100, [3]int{100, 1, 100}) || wins(100, 1, 100, [3]int{101, 1, 100}) || solve(fixture, false) != 78 || solve(fixture, true) != 148 {
		panic("shop tests failed")
	}
	input, err := os.ReadFile("../input.txt")
	if err != nil {
		panic(err)
	}
	fmt.Printf("Go: %d\n", solve(string(input), false))
}
