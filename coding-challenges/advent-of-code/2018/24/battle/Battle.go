package battle

import (
	"regexp"
	"sort"
	"strconv"
	"strings"
)

type Group struct {
	team                          int
	units, hp, attack, initiative int64
	kind                          string
	weak, immune                  map[string]bool
}

// shortcut: group values fit 1..10^6 and at most 10^4 groups, use wider arithmetic for larger armies.
func Parse(source string) []Group {
	re := regexp.MustCompile(`^(\d+) units each with (\d+) hit points(?: \(([^)]+)\))? with an attack that does (\d+) ([a-z]+) damage at initiative (\d+)$`)
	groups := []Group{}
	team := -1
	seen := map[int64]bool{}
	number := func(s string) int64 {
		v, e := strconv.ParseInt(s, 10, 64)
		if e != nil || v <= 0 || v > 1000000 {
			panic("Group values must be in 1..1000000")
		}
		return v
	}
	for _, line := range strings.Split(source, "\n") {
		line = strings.TrimSpace(line)
		if line == "" {
			continue
		}
		if line == "Immune System:" {
			team = 0
			continue
		}
		if line == "Infection:" {
			team = 1
			continue
		}
		m := re.FindStringSubmatch(line)
		if m == nil || team < 0 {
			panic("Invalid army group")
		}
		g := Group{team, number(m[1]), number(m[2]), number(m[4]), number(m[6]), m[5], map[string]bool{}, map[string]bool{}}
		if seen[g.initiative] {
			panic("Duplicate initiative")
		}
		seen[g.initiative] = true
		for _, trait := range strings.Split(m[3], "; ") {
			if trait == "" {
				continue
			}
			var target map[string]bool
			var text string
			if strings.HasPrefix(trait, "weak to ") {
				target = g.weak
				text = trait[8:]
			} else if strings.HasPrefix(trait, "immune to ") {
				target = g.immune
				text = trait[10:]
			} else {
				panic("Invalid trait")
			}
			for _, k := range strings.Split(text, ", ") {
				target[k] = true
			}
		}
		for k := range g.weak {
			if g.immune[k] {
				panic("Conflicting traits")
			}
		}
		groups = append(groups, g)
	}
	teams := [2]bool{}
	for _, g := range groups {
		teams[g.team] = true
	}
	if !teams[0] || !teams[1] || len(groups) > 10000 {
		panic("Both armies required, maximum 10000 groups")
	}
	return groups
}
func power(g Group, n, boost int64) int64 {
	if g.team == 0 {
		return n * (g.attack + boost)
	}
	return n * g.attack
}
func damage(a, b Group, n, boost int64) int64 {
	if b.immune[a.kind] {
		return 0
	}
	p := power(a, n, boost)
	if b.weak[a.kind] {
		p *= 2
	}
	return p
}
func Fight(groups []Group, boost int64) (int, int64) {
	units := make([]int64, len(groups))
	for i, g := range groups {
		units[i] = g.units
	}
	for {
		alive := []int{}
		var total int64
		teams := [2]bool{}
		for i, n := range units {
			total += n
			if n > 0 {
				alive = append(alive, i)
				teams[groups[i].team] = true
			}
		}
		if !teams[0] {
			return 1, total
		}
		if !teams[1] {
			return 0, total
		}
		sort.Slice(alive, func(a, b int) bool {
			i, j := alive[a], alive[b]
			p, q := power(groups[i], units[i], boost), power(groups[j], units[j], boost)
			return p > q || p == q && groups[i].initiative > groups[j].initiative
		})
		chosen := make([]bool, len(groups))
		targets := make([]int, len(groups))
		for i := range targets {
			targets[i] = -1
		}
		for _, i := range alive {
			best := -1
			for _, j := range alive {
				if chosen[j] || groups[i].team == groups[j].team || damage(groups[i], groups[j], units[i], boost) == 0 {
					continue
				}
				if best < 0 {
					best = j
					continue
				}
				d, e := damage(groups[i], groups[j], units[i], boost), damage(groups[i], groups[best], units[i], boost)
				p, q := power(groups[j], units[j], boost), power(groups[best], units[best], boost)
				if d > e || d == e && (p > q || p == q && groups[j].initiative > groups[best].initiative) {
					best = j
				}
			}
			if best >= 0 {
				targets[i] = best
				chosen[best] = true
			}
		}
		sort.Slice(alive, func(a, b int) bool { return groups[alive[a]].initiative > groups[alive[b]].initiative })
		var killed int64
		for _, i := range alive {
			j := targets[i]
			if j < 0 {
				continue
			}
			loss := min(units[j], damage(groups[i], groups[j], units[i], boost)/groups[j].hp)
			units[j] -= loss
			killed += loss
		}
		if killed == 0 {
			return -1, total
		}
	}
}
func MinimumWinningBoost(groups []Group) int64 {
	// The bound fixes all possible power orderings and makes immune hits kill whole groups.
	var maxUnits, maxAttack, maxHP int64
	for _, g := range groups {
		maxUnits = max(maxUnits, g.units)
		maxAttack = max(maxAttack, g.attack)
		if g.team == 1 {
			maxHP = max(maxHP, g.units*g.hp)
		}
	}
	bound := 1 + max(maxUnits*maxAttack, maxHP)
	for boost := int64(0); boost <= bound; boost++ {
		winner, n := Fight(groups, boost)
		if winner == 0 {
			return n
		}
	}
	panic("No winning boost")
}
func Check() {
	nonmonotonic := Parse("Immune System:\n10 units each with 17 hit points (weak to cold) with an attack that does 5 cold damage at initiative 6\n7 units each with 30 hit points (weak to slashing) with an attack that does 13 fire damage at initiative 4\n2 units each with 52 hit points with an attack that does 11 slashing damage at initiative 2\nInfection:\n13 units each with 38 hit points with an attack that does 12 fire damage at initiative 5\n3 units each with 11 hit points with an attack that does 13 slashing damage at initiative 3\n9 units each with 37 hit points (weak to fire) with an attack that does 3 cold damage at initiative 1")
	_, base := Fight(nonmonotonic, 0)
	early, nleft := Fight(nonmonotonic, 11)
	later, _ := Fight(nonmonotonic, 14)
	if base != 16 || early != 0 || nleft != 5 || later != -1 || MinimumWinningBoost(nonmonotonic) != 5 {
		panic("Nonmonotonic boost test")
	}
	win := "Immune System:\n1 units each with 10 hit points with an attack that does 10 fire damage at initiative 2\nInfection:\n1 units each with 10 hit points with an attack that does 1 cold damage at initiative 1"
	w, n := Fight(Parse(win), 0)
	s, t := Fight(Parse(strings.ReplaceAll(win, "10 fire", "1 fire")), 0)
	if w != 0 || n != 1 || MinimumWinningBoost(Parse(win)) != 1 || s != -1 || t != 2 {
		panic("Battle test")
	}
}
