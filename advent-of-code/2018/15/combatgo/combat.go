package combat

import (
	"fmt"
	"sort"
	"strings"
)

type unit struct {
	pos  int
	kind byte
	hp   int
}

func parse(source string) (int, string, []unit) {
	rows := strings.Split(strings.TrimSpace(source), "\n")
	if len(rows) < 3 || len(rows[0]) < 3 {
		panic("Invalid map")
	}
	w := len(rows[0])
	for i, r := range rows {
		r = strings.TrimSuffix(r, "\r")
		rows[i] = r
		if len(r) != w {
			panic("Invalid map")
		}
		for j, c := range []byte(r) {
			if !strings.ContainsRune("#.EG", rune(c)) {
				panic("Invalid map")
			}
			if (i == 0 || i == len(rows)-1 || j == 0 || j == w-1) && c != '#' {
				panic("Map must be enclosed")
			}
		}
	}
	grid := strings.Join(rows, "")
	units := []unit{}
	for p, c := range []byte(grid) {
		if c == 'E' || c == 'G' {
			units = append(units, unit{p, c, 200})
		}
	}
	if len(units) == 0 {
		panic("No units")
	}
	return w, grid, units
}

func neighbours(p, w int) [4]int { return [4]int{p - w, p - 1, p + 1, p + w} }

func Battle(source string, power int, protect bool) (int64, bool) {
	w, grid, units := parse(source)
	seen := map[string]bool{}
	for rounds := int64(0); ; rounds++ {
		var state strings.Builder
		for _, u := range units {
			fmt.Fprintf(&state, "%d:%d,", u.pos, u.hp)
		}
		key := state.String()
		if seen[key] {
			return 0, false
		}
		seen[key] = true
		order := make([]int, len(units))
		for i := range order {
			order[i] = i
		}
		sort.Slice(order, func(i, j int) bool { return units[order[i]].pos < units[order[j]].pos })
		for _, i := range order {
			if units[i].hp <= 0 {
				continue
			}
			enemies := []int{}
			for j, u := range units {
				if u.hp > 0 && u.kind != units[i].kind {
					enemies = append(enemies, j)
				}
			}
			if len(enemies) == 0 {
				total := int64(0)
				for _, u := range units {
					if u.hp > 0 {
						total += int64(u.hp)
					}
				}
				if total > 0 && rounds > int64(^uint64(0)>>1)/total {
					panic("Outcome overflow")
				}
				return rounds * total, true
			}
			adjacent := func() []int {
				out := []int{}
				for _, j := range enemies {
					for _, n := range neighbours(units[i].pos, w) {
						if units[j].pos == n {
							out = append(out, j)
							break
						}
					}
				}
				return out
			}
			if len(adjacent()) == 0 {
				occupied := make([]bool, len(grid))
				for j, u := range units {
					if i != j && u.hp > 0 {
						occupied[u.pos] = true
					}
				}
				targets := make([]bool, len(grid))
				for _, j := range enemies {
					for _, n := range neighbours(units[j].pos, w) {
						if grid[n] != '#' && !occupied[n] {
							targets[n] = true
						}
					}
				}
				distance := make([]int, len(grid))
				for p := range distance {
					distance[p] = -1
				}
				first := make([]int, len(grid))
				queue := []int{units[i].pos}
				distance[units[i].pos] = 0
				for head := 0; head < len(queue); head++ {
					p := queue[head]
					for _, n := range neighbours(p, w) {
						if grid[n] != '#' && !occupied[n] && distance[n] < 0 {
							distance[n] = distance[p] + 1
							first[n] = first[p]
							if distance[p] == 0 {
								first[n] = n
							}
							queue = append(queue, n)
						}
					}
				}
				target := -1
				for p, t := range targets {
					if t && distance[p] >= 0 && (target < 0 || distance[p] < distance[target] || distance[p] == distance[target] && p < target) {
						target = p
					}
				}
				if target >= 0 {
					units[i].pos = first[target]
				}
			}
			victim := -1
			for _, j := range adjacent() {
				if victim < 0 || units[j].hp < units[victim].hp || units[j].hp == units[victim].hp && units[j].pos < units[victim].pos {
					victim = j
				}
			}
			if victim >= 0 {
				damage := 3
				if units[i].kind == 'E' {
					damage = power
				}
				units[victim].hp -= damage
				if protect && units[victim].kind == 'E' && units[victim].hp <= 0 {
					return 0, false
				}
			}
		}
	}
}

func Solve(source string, part2 bool) int64 {
	if !part2 {
		if answer, ok := Battle(source, 3, false); ok {
			return answer
		}
		panic("Stalemate")
	}
	_, _, units := parse(source)
	elves := false
	for _, u := range units {
		if u.kind == 'E' {
			elves = true
		}
	}
	if !elves {
		panic("No elves")
	}
	// Above 200 every elf attack already kills in one hit.
	for power := 3; power <= 200; power++ {
		if answer, ok := Battle(source, power, true); ok {
			return answer
		}
	}
	panic("No casualty-free elf victory (stalemate or unavoidable death)")
}

func Check() {
	const sample = "#######\n#.G...#\n#...EG#\n#.#.#G#\n#..G#E#\n#.....#\n#######"
	if Solve(sample, false) != 27730 || Solve(sample, true) != 4988 || Solve("#####\n#EG.#\n#####", false) != 134 || Solve("#####\n#EG.#\n#####", true) != 134 {
		panic("Assertion failed")
	}
	if _, ok := Battle("#####\n#E#G#\n#####", 3, false); ok {
		panic("Expected stalemate")
	}
}
