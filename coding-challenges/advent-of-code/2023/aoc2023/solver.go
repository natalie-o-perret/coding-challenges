package aoc2023

import (
	"container/heap"
	"encoding/json"
	"fmt"
	"math/big"
	"os"
	"regexp"
	"sort"
	"strconv"
	"strings"
)

type point struct{ x, y int }

var dirs = []point{{1, 0}, {0, 1}, {-1, 0}, {0, -1}}
var numberRE = regexp.MustCompile(`-?\d+`)

func must(ok bool) {
	if !ok {
		panic("invalid input or failed assertion")
	}
}
func integer(s string) int64 {
	n, e := strconv.ParseInt(s, 10, 64)
	if e != nil {
		panic(e)
	}
	return n
}
func nums(s string) []int64 {
	out := []int64{}
	for _, v := range numberRE.FindAllString(s, -1) {
		out = append(out, integer(v))
	}
	return out
}
func lines(s string) []string { return strings.Split(strings.Trim(s, "\n"), "\n") }
func grid(s string) []string {
	g := lines(s)
	must(len(g) > 0 && len(g[0]) > 0)
	for _, r := range g {
		must(len(r) == len(g[0]))
	}
	return g
}
func abs(n int64) int64 {
	if n < 0 {
		return -n
	}
	return n
}
func mod(a, b int) int     { return (a%b + b) % b }
func add(a, b point) point { return point{a.x + b.x, a.y + b.y} }
func Solve(day, part int, input string) string {
	s := strings.Trim(strings.ReplaceAll(input, "\r\n", "\n"), "\n")
	switch day {
	case 1:
		return fmt.Sprint(calibration(s, part))
	case 2:
		return fmt.Sprint(cubes(s, part))
	case 3:
		return fmt.Sprint(schematic(s, part))
	case 4:
		return fmt.Sprint(cards(s, part))
	case 5:
		return fmt.Sprint(almanac(s, part))
	case 6:
		return races(s, part).String()
	case 7:
		return fmt.Sprint(camel(s, part))
	case 8:
		return desert(s, part).String()
	case 9:
		return fmt.Sprint(history(s, part))
	case 10:
		return fmt.Sprint(pipes(s, part))
	case 11:
		return fmt.Sprint(galaxies(s, part))
	case 12:
		return fmt.Sprint(springs(s, part))
	case 13:
		return fmt.Sprint(mirrors(s, part))
	case 14:
		return fmt.Sprint(rocks(s, part))
	case 15:
		return fmt.Sprint(lenses(s, part))
	case 16:
		return fmt.Sprint(beams(s, part))
	case 17:
		return fmt.Sprint(crucible(s, part))
	case 18:
		return lagoon(s, part).String()
	case 19:
		return fmt.Sprint(workflows(s, part))
	case 20:
		return pulses(s, part).String()
	case 21:
		if part == 1 {
			return fmt.Sprint(Garden(s, 64, false))
		}
		return fmt.Sprint(Garden(s, 26501365, true))
	case 22:
		return fmt.Sprint(bricks(s, part))
	case 23:
		return fmt.Sprint(hike(s, part))
	case 24:
		if part == 1 {
			return fmt.Sprint(Intersections(s, 200000000000000, 400000000000000))
		}
		return rock(s).String()
	case 25:
		must(part == 1)
		return fmt.Sprint(cut(s))
	}
	panic("invalid day")
}
func Check(day, part int) {
	data, e := os.ReadFile("../../examples.json")
	if e != nil {
		panic(e)
	}
	var fs []struct {
		Day     int
		Input   string
		Answers []json.RawMessage
	}
	if e = json.Unmarshal(data, &fs); e != nil {
		panic(e)
	}
	for _, f := range fs {
		if f.Day == day {
			expected := strings.Trim(string(f.Answers[part-1]), `"`)
			must(Solve(day, part, f.Input) == expected)
			if day == 21 {
				must(Garden("S.#\n#..\n.#.", 201, true) == 202)
				must(Garden("###\n#S#\n###", 202, true) == 0)
			}
			return
		}
	}
	panic("missing example")
}
func calibration(s string, part int) int64 {
	words := []string{"zero", "one", "two", "three", "four", "five", "six", "seven", "eight", "nine"}
	total := int64(0)
	for _, line := range lines(s) {
		ds := []int{}
		for i := 0; i < len(line); i++ {
			if line[i] >= '0' && line[i] <= '9' {
				ds = append(ds, int(line[i]-'0'))
			} else if part == 2 {
				for n, w := range words {
					if n > 0 && strings.HasPrefix(line[i:], w) {
						ds = append(ds, n)
					}
				}
			}
		}
		must(len(ds) > 0)
		total += int64(10*ds[0] + ds[len(ds)-1])
	}
	return total
}
func cubes(s string, part int) int64 {
	total := int64(0)
	limits := []int64{12, 13, 14}
	colours := map[string]int{"red": 0, "green": 1, "blue": 2}
	for _, line := range lines(s) {
		halves := strings.Split(line, ":")
		mx := make([]int64, 3)
		for _, draw := range strings.Split(halves[1], ";") {
			counts := make([]int64, 3)
			for _, raw := range strings.Split(draw, ",") {
				f := strings.Fields(raw)
				c, ok := colours[f[1]]
				must(ok)
				n := integer(f[0])
				must(n >= 0)
				counts[c] += n
			}
			for c := range mx {
				mx[c] = max(mx[c], counts[c])
			}
		}
		if part == 1 {
			ok := true
			for c := range mx {
				ok = ok && mx[c] <= limits[c]
			}
			if ok {
				total += nums(halves[0])[0]
			}
		} else {
			total += mx[0] * mx[1] * mx[2]
		}
	}
	return total
}
func schematic(s string, part int) int64 {
	g := grid(s)
	adj := map[point][]int64{}
	total := int64(0)
	for y, row := range g {
		for _, span := range numberRE.FindAllStringIndex(row, -1) {
			value := integer(row[span[0]:span[1]])
			symbols := map[point]bool{}
			for yy := max(0, y-1); yy < min(len(g), y+2); yy++ {
				for x := max(0, span[0]-1); x < min(len(row), span[1]+1); x++ {
					c := g[yy][x]
					if c != '.' && (c < '0' || c > '9') {
						symbols[point{x, yy}] = true
					}
				}
			}
			if len(symbols) > 0 {
				total += value
			}
			for p := range symbols {
				adj[p] = append(adj[p], value)
			}
		}
	}
	if part == 1 {
		return total
	}
	total = 0
	for p, vs := range adj {
		if g[p.y][p.x] == '*' && len(vs) == 2 {
			total += vs[0] * vs[1]
		}
	}
	return total
}
func cards(s string, part int) int64 {
	ls := lines(s)
	copies := make([]int64, len(ls))
	for i := range copies {
		copies[i] = 1
	}
	total := int64(0)
	for i, line := range ls {
		halves := strings.Split(strings.Split(line, ":")[1], "|")
		left, right := map[int64]bool{}, map[int64]bool{}
		for _, n := range nums(halves[0]) {
			left[n] = true
		}
		for _, n := range nums(halves[1]) {
			right[n] = true
		}
		n := 0
		for v := range left {
			if right[v] {
				n++
			}
		}
		if n > 0 {
			must(n < 64)
			total += int64(1) << (n - 1)
		}
		for j := i + 1; j < min(len(ls), i+n+1); j++ {
			copies[j] += copies[i]
		}
	}
	if part == 2 {
		total = 0
		for _, n := range copies {
			total += n
		}
	}
	return total
}

type interval struct{ lo, hi int64 }

func almanac(s string, part int) int64 {
	blocks := strings.Split(s, "\n\n")
	seeds := nums(blocks[0])
	ranges := []interval{}
	if part == 1 {
		for _, n := range seeds {
			ranges = append(ranges, interval{n, n + 1})
		}
	} else {
		must(len(seeds)%2 == 0)
		for i := 0; i < len(seeds); i += 2 {
			if seeds[i+1] > 0 {
				ranges = append(ranges, interval{seeds[i], seeds[i] + seeds[i+1]})
			}
		}
	}
	for _, block := range blocks[1:] {
		result := []interval{}
		rules := [][]int64{}
		for _, l := range lines(block)[1:] {
			r := nums(l)
			must(len(r) == 3 && r[2] >= 0)
			rules = append(rules, r)
		}
		for _, in := range ranges {
			pending := []interval{in}
			for _, r := range rules {
				rest := []interval{}
				for _, p := range pending {
					x, y := max(p.lo, r[1]), min(p.hi, r[1]+r[2])
					if x >= y {
						rest = append(rest, p)
					} else {
						result = append(result, interval{x + r[0] - r[1], y + r[0] - r[1]})
						if p.lo < x {
							rest = append(rest, interval{p.lo, x})
						}
						if y < p.hi {
							rest = append(rest, interval{y, p.hi})
						}
					}
				}
				pending = rest
			}
			result = append(result, pending...)
		}
		ranges = result
	}
	must(len(ranges) > 0)
	answer := ranges[0].lo
	for _, r := range ranges {
		answer = min(answer, r.lo)
	}
	return answer
}
func bi(n int64) *big.Int { return big.NewInt(n) }
func races(s string, part int) *big.Int {
	values := [][]*big.Int{}
	for _, l := range lines(s) {
		raw := numberRE.FindAllString(l, -1)
		if part == 2 {
			raw = []string{strings.Join(raw, "")}
		}
		vs := []*big.Int{}
		for _, n := range raw {
			v, ok := new(big.Int).SetString(n, 10)
			must(ok)
			vs = append(vs, v)
		}
		values = append(values, vs)
	}
	must(len(values) == 2 && len(values[0]) == len(values[1]))
	total := bi(1)
	for i, t := range values[0] {
		d := values[1][i]
		lo, hi := bi(0), new(big.Int).Add(new(big.Int).Quo(t, bi(2)), bi(1))
		for lo.Cmp(hi) < 0 {
			mid := new(big.Int).Quo(new(big.Int).Add(lo, hi), bi(2))
			travel := new(big.Int).Mul(mid, new(big.Int).Sub(t, mid))
			if travel.Cmp(d) > 0 {
				hi = mid
			} else {
				lo = new(big.Int).Add(mid, bi(1))
			}
		}
		count := new(big.Int).Add(new(big.Int).Sub(t, new(big.Int).Mul(bi(2), lo)), bi(1))
		if count.Sign() < 0 {
			count = bi(0)
		}
		total.Mul(total, count)
	}
	return total
}
func camel(s string, part int) int64 {
	order := "23456789TJQKA"
	if part == 2 {
		order = "J23456789TQKA"
	}
	type hand struct {
		key string
		bid int64
	}
	hands := []hand{}
	for _, line := range lines(s) {
		f := strings.Fields(line)
		must(len(f[0]) == 5)
		counts := map[byte]int{}
		for _, c := range []byte(f[0]) {
			must(strings.IndexByte(order, c) >= 0)
			counts[c]++
		}
		j := 0
		if part == 2 {
			j = counts['J']
			delete(counts, 'J')
		}
		groups := []int{}
		for _, c := range counts {
			groups = append(groups, c)
		}
		sort.Sort(sort.Reverse(sort.IntSlice(groups)))
		if len(groups) == 0 {
			groups = []int{0}
		}
		groups[0] += j
		key := make([]byte, 5)
		for i, c := range groups {
			key[i] = byte(c)
		}
		for _, c := range []byte(f[0]) {
			key = append(key, byte(strings.IndexByte(order, c)))
		}
		hands = append(hands, hand{string(key), integer(f[1])})
	}
	sort.SliceStable(hands, func(i, j int) bool { return hands[i].key < hands[j].key })
	total := int64(0)
	for i, h := range hands {
		total += int64(i+1) * h.bid
	}
	return total
}

type congruence struct{ a, m *big.Int }

func crt(a congruence, b, period int64) (congruence, bool) {
	n := bi(period)
	g, x := new(big.Int), new(big.Int)
	g.GCD(x, nil, a.m, n)
	diff := new(big.Int).Sub(bi(b), a.a)
	if new(big.Int).Mod(diff, g).Sign() != 0 {
		return congruence{}, false
	}
	q := new(big.Int).Quo(n, g)
	k := new(big.Int).Mod(new(big.Int).Mul(new(big.Int).Quo(diff, g), x), q)
	m := new(big.Int).Mul(a.m, q)
	v := new(big.Int).Mod(new(big.Int).Add(a.a, new(big.Int).Mul(a.m, k)), m)
	return congruence{v, m}, true
}
func atLeast(c congruence, minimum int64) *big.Int {
	if c.a.Cmp(bi(minimum)) >= 0 {
		return new(big.Int).Set(c.a)
	}
	delta := new(big.Int).Sub(bi(minimum), c.a)
	q := new(big.Int).Quo(new(big.Int).Add(delta, new(big.Int).Sub(c.m, bi(1))), c.m)
	return new(big.Int).Add(c.a, new(big.Int).Mul(c.m, q))
}
func combine(cs []congruence, period int64, rs map[int64]bool) []congruence {
	out := []congruence{}
	seen := map[string]bool{}
	for _, c := range cs {
		for r := range rs {
			if v, ok := crt(c, r, period); ok {
				k := v.a.String() + ":" + v.m.String()
				if !seen[k] {
					seen[k] = true
					out = append(out, v)
				}
			}
		}
	}
	return out
}
func desert(s string, part int) *big.Int {
	ls := lines(s)
	steps := ls[0]
	must(len(steps) > 0)
	graph := map[string][2]string{}
	re := regexp.MustCompile(`[A-Za-z0-9]+`)
	for _, l := range ls[1:] {
		if strings.TrimSpace(l) != "" {
			n := re.FindAllString(l, -1)
			must(len(n) == 3)
			graph[n[0]] = [2]string{n[1], n[2]}
		}
	}
	starts := []string{"AAA"}
	if part == 2 {
		starts = nil
		for n := range graph {
			if strings.HasSuffix(n, "A") {
				starts = append(starts, n)
			}
		}
	}
	type cyc struct {
		mu, period int64
		hits       map[int64]bool
	}
	cycles := []cyc{}
	threshold := int64(0)
	for _, start := range starts {
		seen := map[string]int64{}
		hits := map[int64]bool{}
		node, t := start, int64(0)
		for {
			key := fmt.Sprint(node, ":", t%int64(len(steps)))
			if mu, ok := seen[key]; ok {
				cycles = append(cycles, cyc{mu, t - mu, hits})
				threshold = max(threshold, mu)
				break
			}
			seen[key] = t
			if (part == 1 && node == "ZZZ") || (part == 2 && strings.HasSuffix(node, "Z")) {
				hits[t] = true
			}
			d := 0
			must(steps[t%int64(len(steps))] == 'L' || steps[t%int64(len(steps))] == 'R')
			if steps[t%int64(len(steps))] == 'R' {
				d = 1
			}
			next, ok := graph[node]
			must(ok)
			node = next[d]
			t++
		}
	}
	for t := int64(0); t < threshold; t++ {
		all := true
		for _, c := range cycles {
			found := c.hits[t]
			if t >= c.mu {
				found = false
				for h := range c.hits {
					if h >= c.mu && (t-h)%c.period == 0 {
						found = true
					}
				}
			}
			all = all && found
		}
		if all {
			return bi(t)
		}
	}
	cs := []congruence{{bi(0), bi(1)}}
	for _, c := range cycles {
		rs := map[int64]bool{}
		for h := range c.hits {
			if h >= c.mu {
				rs[h%c.period] = true
			}
		}
		cs = combine(cs, c.period, rs)
	}
	must(len(cs) > 0)
	answer := atLeast(cs[0], threshold)
	for _, c := range cs[1:] {
		t := atLeast(c, threshold)
		if t.Cmp(answer) < 0 {
			answer = t
		}
	}
	return answer
}
func history(s string, part int) int64 {
	total := int64(0)
	for _, l := range lines(s) {
		row := nums(l)
		if part == 2 {
			for i, j := 0, len(row)-1; i < j; i, j = i+1, j-1 {
				row[i], row[j] = row[j], row[i]
			}
		}
		for len(row) > 0 {
			total += row[len(row)-1]
			next := make([]int64, len(row)-1)
			for i := range next {
				next[i] = row[i+1] - row[i]
			}
			row = next
		}
	}
	return total
}
func pipes(s string, part int) int64 {
	g := grid(s)
	ps := map[byte][]int{'|': {1, 3}, '-': {0, 2}, 'L': {0, 3}, 'J': {2, 3}, '7': {1, 2}, 'F': {0, 1}}
	start := point{}
	count := 0
	for y, r := range g {
		for x, c := range []byte(r) {
			if c == 'S' {
				start = point{x, y}
				count++
			}
		}
	}
	must(count == 1)
	connections := []int{}
	for d, dir := range dirs {
		p := add(start, dir)
		if p.x >= 0 && p.x < len(g[0]) && p.y >= 0 && p.y < len(g) {
			for _, e := range ps[g[p.y][p.x]] {
				if e == (d+2)%4 {
					connections = append(connections, d)
				}
			}
		}
	}
	must(len(connections) == 2)
	path := []point{start}
	seen := map[point]bool{start: true}
	previous, current := point{-1, -1}, start
	for {
		exits := ps[g[current.y][current.x]]
		if current == start {
			exits = connections
		}
		next := point{-1, -1}
		for _, d := range exits {
			p := add(current, dirs[d])
			if p != previous {
				next = p
				break
			}
		}
		if next == start {
			break
		}
		must(!seen[next] && next.x >= 0 && next.y >= 0 && next.y < len(g) && next.x < len(g[0]))
		seen[next] = true
		path = append(path, next)
		previous, current = current, next
	}
	if part == 1 {
		return int64(len(path) / 2)
	}
	area := int64(0)
	for i, p := range path {
		q := path[(i+1)%len(path)]
		area += int64(p.x*q.y - q.x*p.y)
	}
	return (abs(area) - int64(len(path)) + 2) / 2
}
func galaxies(s string, part int) int64 {
	g := grid(s)
	ex, ey := []int{}, []int{}
	for y, r := range g {
		if !strings.Contains(r, "#") {
			ey = append(ey, y)
		}
	}
	for x := 0; x < len(g[0]); x++ {
		empty := true
		for _, r := range g {
			empty = empty && r[x] != '#'
		}
		if empty {
			ex = append(ex, x)
		}
	}
	scale := int64(1)
	if part == 2 {
		scale = 999999
	}
	type p64 struct{ x, y int64 }
	ps := []p64{}
	for y, r := range g {
		for x, c := range []byte(r) {
			if c == '#' {
				xx, yy := int64(x), int64(y)
				for _, e := range ex {
					if e < x {
						xx += scale
					}
				}
				for _, e := range ey {
					if e < y {
						yy += scale
					}
				}
				ps = append(ps, p64{xx, yy})
			}
		}
	}
	total := int64(0)
	for i, p := range ps {
		for _, q := range ps[i+1:] {
			total += abs(p.x-q.x) + abs(p.y-q.y)
		}
	}
	return total
}
func springs(s string, part int) int64 {
	total := int64(0)
	for _, l := range lines(s) {
		f := strings.Fields(l)
		n := 1
		if part == 2 {
			n = 5
		}
		parts := []string{}
		groups := []int64{}
		for i := 0; i < n; i++ {
			parts = append(parts, f[0])
			groups = append(groups, nums(f[1])...)
		}
		pattern := strings.Join(parts, "?")
		memo := map[[3]int]int64{}
		var visit func(int, int, int) int64
		visit = func(i, j, run int) int64 {
			if i == len(pattern) {
				if (j == len(groups) && run == 0) || (j == len(groups)-1 && int64(run) == groups[j]) {
					return 1
				}
				return 0
			}
			key := [3]int{i, j, run}
			if v, ok := memo[key]; ok {
				return v
			}
			answer := int64(0)
			c := pattern[i]
			must(c == '.' || c == '#' || c == '?')
			if c == '.' || c == '?' {
				if run == 0 {
					answer += visit(i+1, j, 0)
				} else if j < len(groups) && int64(run) == groups[j] {
					answer += visit(i+1, j+1, 0)
				}
			}
			if (c == '#' || c == '?') && j < len(groups) && int64(run) < groups[j] {
				answer += visit(i+1, j, run+1)
			}
			must(answer >= 0)
			memo[key] = answer
			return answer
		}
		total += visit(0, 0, 0)
		must(total >= 0)
	}
	return total
}
func mirrors(s string, part int) int64 {
	total := int64(0)
	for _, block := range strings.Split(s, "\n\n") {
		rows := grid(block)
		cols := []string{}
		for x := 0; x < len(rows[0]); x++ {
			b := []byte{}
			for _, r := range rows {
				b = append(b, r[x])
			}
			cols = append(cols, string(b))
		}
		found := []int{}
		for axis, data := range [][]string{rows, cols} {
			factor := 100
			if axis == 1 {
				factor = 1
			}
			for split := 1; split < len(data); split++ {
				wrong := 0
				for a, b := split-1, split; a >= 0 && b < len(data); a, b = a-1, b+1 {
					for i := range data[a] {
						if data[a][i] != data[b][i] {
							wrong++
						}
					}
				}
				if wrong == part-1 {
					found = append(found, split*factor)
				}
			}
		}
		must(len(found) == 1)
		total += int64(found[0])
	}
	return total
}
func rocks(s string, part int) int64 {
	rows := grid(s)
	g := [][]byte{}
	for _, r := range rows {
		g = append(g, []byte(r))
	}
	h, w := len(g), len(g[0])
	tilt := func(d int) {
		dir := dirs[d]
		for iy := 0; iy < h; iy++ {
			for ix := 0; ix < w; ix++ {
				x, y := ix, iy
				if dir.x > 0 {
					x = w - 1 - ix
				}
				if dir.y > 0 {
					y = h - 1 - iy
				}
				if g[y][x] != 'O' {
					continue
				}
				xx, yy := x, y
				for xx+dir.x >= 0 && xx+dir.x < w && yy+dir.y >= 0 && yy+dir.y < h && g[yy+dir.y][xx+dir.x] == '.' {
					xx += dir.x
					yy += dir.y
				}
				g[y][x] = '.'
				g[yy][xx] = 'O'
			}
		}
	}
	if part == 1 {
		tilt(3)
	} else {
		seen := map[string]int{}
		t := 0
		for t < 1000000000 {
			var b strings.Builder
			for _, r := range g {
				b.Write(r)
			}
			state := b.String()
			if old, ok := seen[state]; ok {
				skip := (1000000000 - t) / (t - old)
				if skip > 0 {
					t += skip * (t - old)
					continue
				}
			}
			seen[state] = t
			for _, d := range []int{3, 2, 1, 0} {
				tilt(d)
			}
			t++
		}
	}
	total := int64(0)
	for y, r := range g {
		for _, c := range r {
			if c == 'O' {
				total += int64(h - y)
			}
		}
	}
	return total
}
func holidayHash(s string) int {
	v := 0
	for _, c := range []byte(s) {
		v = (v + int(c)) * 17 % 256
	}
	return v
}
func lenses(s string, part int) int64 {
	total := int64(0)
	type lens struct {
		label string
		focal int64
	}
	boxes := make([][]lens, 256)
	re := regexp.MustCompile(`^([a-z]+)(-|=\d+)$`)
	for _, raw := range strings.Split(strings.TrimSpace(s), ",") {
		if part == 1 {
			total += int64(holidayHash(raw))
			continue
		}
		f := re.FindStringSubmatch(raw)
		must(f != nil)
		label, op := f[1], f[2]
		box := holidayHash(label)
		at := -1
		for i, v := range boxes[box] {
			if v.label == label {
				at = i
			}
		}
		if op == "-" {
			if at >= 0 {
				boxes[box] = append(boxes[box][:at], boxes[box][at+1:]...)
			}
		} else {
			v := lens{label, integer(op[1:])}
			if at < 0 {
				boxes[box] = append(boxes[box], v)
			} else {
				boxes[box][at] = v
			}
		}
	}
	if part == 2 {
		for i, box := range boxes {
			for j, l := range box {
				total += int64((i+1)*(j+1)) * l.focal
			}
		}
	}
	return total
}
func beams(s string, part int) int64 {
	g := grid(s)
	h, w := len(g), len(g[0])
	beam := func(start [3]int) int64 {
		pending := [][3]int{start}
		seen := map[[3]int]bool{}
		lit := map[point]bool{}
		for len(pending) > 0 {
			p := pending[len(pending)-1]
			pending = pending[:len(pending)-1]
			x, y, d := p[0], p[1], p[2]
			if x < 0 || y < 0 || x >= w || y >= h || seen[p] {
				continue
			}
			seen[p] = true
			lit[point{x, y}] = true
			exits := []int{d}
			switch g[y][x] {
			case '/':
				exits = []int{3 - d}
			case '\\':
				exits = []int{d ^ 1}
			case '|':
				if d%2 == 0 {
					exits = []int{1, 3}
				}
			case '-':
				if d%2 == 1 {
					exits = []int{0, 2}
				}
			case '.':
			default:
				panic("invalid mirror")
			}
			for _, nd := range exits {
				pending = append(pending, [3]int{x + dirs[nd].x, y + dirs[nd].y, nd})
			}
		}
		return int64(len(lit))
	}
	if part == 1 {
		return beam([3]int{0, 0, 0})
	}
	answer := int64(0)
	for x := 0; x < w; x++ {
		answer = max(answer, beam([3]int{x, 0, 1}), beam([3]int{x, h - 1, 3}))
	}
	for y := 0; y < h; y++ {
		answer = max(answer, beam([3]int{0, y, 0}), beam([3]int{w - 1, y, 2}))
	}
	return answer
}

type state struct{ x, y, d, run int }
type item struct {
	p    state
	cost int64
}
type minHeap []item

func (h minHeap) Len() int           { return len(h) }
func (h minHeap) Less(i, j int) bool { return h[i].cost < h[j].cost }
func (h minHeap) Swap(i, j int)      { h[i], h[j] = h[j], h[i] }
func (h *minHeap) Push(v any)        { *h = append(*h, v.(item)) }
func (h *minHeap) Pop() any          { old := *h; v := old[len(old)-1]; *h = old[:len(old)-1]; return v }
func crucible(s string, part int) int64 {
	g := grid(s)
	h, w := len(g), len(g[0])
	minimum, maximum := 1, 3
	if part == 2 {
		minimum, maximum = 4, 10
	}
	start := state{0, 0, -1, 0}
	best := map[state]int64{start: 0}
	queue := &minHeap{{start, 0}}
	heap.Init(queue)
	for queue.Len() > 0 {
		it := heap.Pop(queue).(item)
		p, cost := it.p, it.cost
		if best[p] != cost {
			continue
		}
		if p.x == w-1 && p.y == h-1 && (p.d == -1 || p.run >= minimum) {
			return cost
		}
		for nd, dir := range dirs {
			if p.d >= 0 && (nd == (p.d+2)%4 || (nd != p.d && p.run < minimum)) {
				continue
			}
			run := 1
			if nd == p.d {
				run = p.run + 1
			}
			q := state{p.x + dir.x, p.y + dir.y, nd, run}
			if run > maximum || q.x < 0 || q.y < 0 || q.x >= w || q.y >= h {
				continue
			}
			must(g[q.y][q.x] >= '0' && g[q.y][q.x] <= '9')
			nc := cost + int64(g[q.y][q.x]-'0')
			if old, ok := best[q]; !ok || nc < old {
				best[q] = nc
				heap.Push(queue, item{q, nc})
			}
		}
	}
	panic("no legal crucible path")
}
func lagoon(s string, part int) *big.Int {
	x, y, area, boundary := bi(0), bi(0), bi(0), bi(0)
	for _, line := range lines(s) {
		f := strings.Fields(line)
		d := strings.Index("RDLU", f[0])
		n := integer(f[1])
		if part == 2 {
			v, e := strconv.ParseInt(f[2][2:7], 16, 64)
			if e != nil {
				panic(e)
			}
			n = v
			d = int(f[2][7] - '0')
		}
		must(d >= 0 && d < 4 && n >= 0)
		xx := new(big.Int).Add(x, new(big.Int).Mul(bi(int64(dirs[d].x)), bi(n)))
		yy := new(big.Int).Add(y, new(big.Int).Mul(bi(int64(dirs[d].y)), bi(n)))
		area.Add(area, new(big.Int).Sub(new(big.Int).Mul(x, yy), new(big.Int).Mul(y, xx)))
		boundary.Add(boundary, bi(n))
		x, y = xx, yy
	}
	must(x.Sign() == 0 && y.Sign() == 0)
	return new(big.Int).Add(new(big.Int).Quo(new(big.Int).Add(new(big.Int).Abs(area), boundary), bi(2)), bi(1))
}

type rule struct {
	index int
	op    byte
	n     int64
	dest  string
}

func workflows(s string, part int) int64 {
	blocks := strings.Split(s, "\n\n")
	rules := map[string][]rule{}
	for _, l := range lines(blocks[0]) {
		brace := strings.IndexByte(l, '{')
		name := l[:brace]
		for _, raw := range strings.Split(l[brace+1:len(l)-1], ",") {
			f := strings.Split(raw, ":")
			r := rule{-1, 0, 0, raw}
			if len(f) == 2 {
				r = rule{strings.IndexByte("xmas", f[0][0]), f[0][1], integer(f[0][2:]), f[1]}
				must(r.index >= 0 && (r.op == '<' || r.op == '>'))
			}
			rules[name] = append(rules[name], r)
		}
		must(rules[name][len(rules[name])-1].index == -1)
	}
	if part == 1 {
		total := int64(0)
		re := regexp.MustCompile(`([xmas])=(\d+)`)
		for _, l := range lines(blocks[1]) {
			values := [4]int64{}
			found := map[byte]bool{}
			for _, f := range re.FindAllStringSubmatch(l, -1) {
				values[strings.IndexByte("xmas", f[1][0])] = integer(f[2])
				found[f[1][0]] = true
			}
			must(len(found) == 4)
			node := "in"
			seen := map[string]bool{}
			for node != "A" && node != "R" && !seen[node] {
				seen[node] = true
				for _, r := range rules[node] {
					if r.index < 0 || (r.op == '<' && values[r.index] < r.n) || (r.op == '>' && values[r.index] > r.n) {
						node = r.dest
						break
					}
				}
			}
			if node == "A" {
				for _, v := range values {
					total += v
				}
			}
		}
		return total
	}
	type key struct {
		node   string
		bounds [4]interval
	}
	active := map[key]bool{}
	memo := map[key]int64{}
	var count func(string, [4]interval) int64
	count = func(node string, bounds [4]interval) int64 {
		if node == "R" {
			return 0
		}
		if node == "A" {
			p := int64(1)
			for _, b := range bounds {
				p *= b.hi - b.lo
			}
			return p
		}
		k := key{node, bounds}
		if v, ok := memo[k]; ok {
			return v
		}
		if active[k] {
			return 0
		}
		active[k] = true
		total := int64(0)
		for _, r := range rules[node] {
			if r.index < 0 {
				total += count(r.dest, bounds)
				break
			}
			b := bounds[r.index]
			yes, no := interval{b.lo, min(b.hi, r.n)}, interval{max(b.lo, r.n), b.hi}
			if r.op == '>' {
				yes, no = interval{max(b.lo, r.n+1), b.hi}, interval{b.lo, min(b.hi, r.n+1)}
			}
			if yes.lo < yes.hi {
				branch := bounds
				branch[r.index] = yes
				total += count(r.dest, branch)
			}
			if no.lo >= no.hi {
				break
			}
			bounds[r.index] = no
		}
		delete(active, k)
		memo[k] = total
		return total
	}
	return count("in", [4]interval{{1, 4001}, {1, 4001}, {1, 4001}, {1, 4001}})
}

type module struct {
	kind byte
	dest []string
}
type circuit struct {
	net map[string]module
	ff  map[string]bool
	mem map[string]map[string]bool
}
type event struct {
	path []int
	high bool
}

func newCircuit(net map[string]module) *circuit {
	c := &circuit{net, map[string]bool{}, map[string]map[string]bool{}}
	for n, m := range net {
		if m.kind == '%' {
			c.ff[n] = false
		}
		if m.kind == '&' {
			c.mem[n] = map[string]bool{}
			for source, sm := range net {
				for _, d := range sm.dest {
					if d == n {
						c.mem[n][source] = false
					}
				}
			}
		}
	}
	return c
}
func (c *circuit) key() string {
	names := []string{}
	for n := range c.ff {
		names = append(names, n)
	}
	sort.Strings(names)
	var b strings.Builder
	for _, n := range names {
		if c.ff[n] {
			b.WriteByte('1')
		} else {
			b.WriteByte('0')
		}
	}
	names = nil
	for n := range c.mem {
		names = append(names, n)
	}
	sort.Strings(names)
	b.WriteByte(':')
	for _, n := range names {
		ps := []string{}
		for p := range c.mem[n] {
			ps = append(ps, p)
		}
		sort.Strings(ps)
		for _, p := range ps {
			if c.mem[n][p] {
				b.WriteByte('1')
			} else {
				b.WriteByte('0')
			}
		}
	}
	return b.String()
}
func (c *circuit) press(allowed map[string]bool, gate string) ([2]int64, []event, bool) {
	type pulse struct {
		source, name string
		high         bool
		path         []int
	}
	queue := []pulse{{"button", "broadcaster", false, nil}}
	counts := [2]int64{}
	events := []event{}
	rx := false
	for head := 0; head < len(queue); head++ {
		p := queue[head]
		high := p.high
		if high {
			counts[1]++
		} else {
			counts[0]++
		}
		rx = rx || (p.name == "rx" && !high)
		if p.name == gate {
			events = append(events, event{p.path, high})
			continue
		}
		m, ok := c.net[p.name]
		if !ok || (allowed != nil && p.name != "broadcaster" && !allowed[p.name]) {
			continue
		}
		if m.kind == '%' {
			if high {
				continue
			}
			c.ff[p.name] = !c.ff[p.name]
			high = c.ff[p.name]
		} else if m.kind == '&' {
			c.mem[p.name][p.source] = high
			high = false
			for _, v := range c.mem[p.name] {
				if !v {
					high = true
				}
			}
		}
		for i, d := range m.dest {
			if allowed == nil || allowed[d] || d == gate {
				path := append(append([]int{}, p.path...), i)
				queue = append(queue, pulse{p.name, d, high, path})
			}
		}
	}
	return counts, events, rx
}
func pathCompare(a, b []int) int {
	if len(a) < len(b) {
		return -1
	}
	if len(a) > len(b) {
		return 1
	}
	for i := range a {
		if a[i] < b[i] {
			return -1
		}
		if a[i] > b[i] {
			return 1
		}
	}
	return 0
}

type pulseRow struct {
	last   bool
	events []event
}
type pulseCycle struct {
	mu, period int
	rows       []pulseRow
}

func branches(net map[string]module) []pulseCycle {
	parents := []string{}
	for n, m := range net {
		for _, d := range m.dest {
			if d == "rx" {
				parents = append(parents, n)
			}
		}
	}
	if len(parents) != 1 || net[parents[0]].kind != '&' {
		return nil
	}
	gate := parents[0]
	sources := []string{}
	for n, m := range net {
		for _, d := range m.dest {
			if d == "broadcaster" {
				return nil
			}
			if d == gate {
				sources = append(sources, n)
			}
		}
	}
	if len(sources) == 0 {
		return nil
	}
	used := map[string]bool{}
	bs := []map[string]bool{}
	for _, source := range sources {
		if source == "broadcaster" {
			return nil
		}
		branch := map[string]bool{}
		stack := []string{source}
		for len(stack) > 0 {
			n := stack[len(stack)-1]
			stack = stack[:len(stack)-1]
			if n == "broadcaster" || branch[n] {
				continue
			}
			if n == gate {
				return nil
			}
			branch[n] = true
			for p, m := range net {
				for _, d := range m.dest {
					if d == n {
						stack = append(stack, p)
					}
				}
			}
		}
		for n := range branch {
			if used[n] {
				return nil
			}
			used[n] = true
		}
		bs = append(bs, branch)
	}
	cycles := []pulseCycle{}
	for _, branch := range bs {
		c := newCircuit(net)
		seen := map[string]int{}
		rows := []pulseRow{}
		last := false
		for {
			key := fmt.Sprint(c.key(), last)
			if mu, ok := seen[key]; ok {
				cycles = append(cycles, pulseCycle{mu, len(rows) - mu, rows})
				break
			}
			seen[key] = len(rows)
			_, events, _ := c.press(branch, gate)
			rows = append(rows, pulseRow{last, events})
			if len(events) > 0 {
				last = events[len(events)-1].high
			}
		}
	}
	return cycles
}
func pulses(s string, part int) *big.Int {
	net := map[string]module{}
	for _, l := range lines(s) {
		f := strings.Split(l, " -> ")
		kind := byte('b')
		name := f[0]
		if name[0] == '%' || name[0] == '&' {
			kind = name[0]
			name = name[1:]
		}
		_, exists := net[name]
		must(!exists)
		net[name] = module{kind, strings.Split(f[1], ", ")}
	}
	_, ok := net["broadcaster"]
	must(ok)
	c := newCircuit(net)
	if part == 1 {
		total := [2]int64{}
		for i := 0; i < 1000; i++ {
			ns, _, _ := c.press(nil, "")
			total[0] += ns[0]
			total[1] += ns[1]
		}
		return new(big.Int).Mul(bi(total[0]), bi(total[1]))
	}
	cycles := branches(net)
	if cycles != nil {
		threshold := 1
		keys := map[string][]int{}
		for _, cy := range cycles {
			threshold = max(threshold, cy.mu+1)
			for _, row := range cy.rows[cy.mu:] {
				for _, e := range row.events {
					if e.high {
						keys[fmt.Sprint(e.path)] = e.path
					}
				}
			}
		}
		for t := 1; t < threshold; t++ {
			_, _, rx := c.press(nil, "")
			if rx {
				return bi(int64(t))
			}
		}
		var answer *big.Int
		for _, key := range keys {
			type allowed struct {
				period       int64
				rs, triggers map[int64]bool
			}
			all := []allowed{}
			for _, cy := range cycles {
				a := allowed{int64(cy.period), map[int64]bool{}, map[int64]bool{}}
				for i := cy.mu; i < cy.mu+cy.period; i++ {
					row := cy.rows[i]
					last := row.last
					for _, e := range row.events {
						cmp := pathCompare(e.path, key)
						if cmp <= 0 {
							last = e.high
						}
						if cmp == 0 && e.high {
							a.triggers[int64((i+1)%cy.period)] = true
						}
					}
					if last {
						a.rs[int64((i+1)%cy.period)] = true
					}
				}
				all = append(all, a)
			}
			for pivot := range cycles {
				cs := []congruence{{bi(0), bi(1)}}
				for i, a := range all {
					rs := a.rs
					if i == pivot {
						rs = map[int64]bool{}
						for r := range a.rs {
							if a.triggers[r] {
								rs[r] = true
							}
						}
					}
					cs = combine(cs, a.period, rs)
				}
				for _, candidate := range cs {
					t := atLeast(candidate, int64(threshold))
					if answer == nil || t.Cmp(answer) < 0 {
						answer = t
					}
				}
			}
		}
		if answer == nil {
			panic("rx never receives low")
		}
		return answer
	}
	seen := map[string]bool{}
	for t := int64(1); ; t++ {
		key := c.key()
		must(!seen[key])
		seen[key] = true
		_, _, rx := c.press(nil, "")
		if rx {
			return bi(t)
		}
	}
}
func gardenWalk(g []string, start point, steps int, infinite bool) int64 {
	n, w := len(g), len(g[0])
	neighbours := func(p point) []point {
		out := []point{}
		for _, d := range dirs {
			q := add(p, d)
			if (infinite || (q.x >= 0 && q.y >= 0 && q.x < w && q.y < n)) && g[mod(q.y, n)][mod(q.x, w)] != '#' {
				out = append(out, q)
			}
		}
		return out
	}
	if steps > 0 && len(neighbours(start)) == 0 {
		return 0
	}
	distances := map[point]int{start: 0}
	queue := []point{start}
	total := int64(0)
	for head := 0; head < len(queue); head++ {
		p := queue[head]
		d := distances[p]
		if d%2 == steps%2 {
			total++
		}
		if d < steps {
			for _, q := range neighbours(p) {
				if _, seen := distances[q]; !seen {
					distances[q] = d + 1
					queue = append(queue, q)
				}
			}
		}
	}
	return total
}
func Garden(s string, steps int, infinite bool) int64 {
	g := grid(s)
	n, w := len(g), len(g[0])
	start := point{}
	count := 0
	for y, r := range g {
		for x, c := range []byte(r) {
			if c == 'S' {
				start = point{x, y}
				count++
			}
		}
	}
	must(count == 1)
	if !infinite || steps <= 200 || n != w {
		return gardenWalk(g, start, steps, infinite)
	}
	open := false
	for _, d := range dirs {
		q := add(start, d)
		open = open || g[mod(q.y, n)][mod(q.x, w)] != '#'
	}
	if !open && steps > 0 {
		return 0
	}
	for k := 1; k <= 4; k++ {
		distances := map[point]int{start: 0}
		queue := []point{start}
		for head := 0; head < len(queue); head++ {
			p := queue[head]
			for _, dir := range dirs {
				q := add(p, dir)
				_, seen := distances[q]
				if !seen && q.x >= -(k+2)*n && q.x < (k+3)*n && q.y >= -(k+2)*n && q.y < (k+3)*n && g[mod(q.y, n)][mod(q.x, n)] != '#' {
					distances[q] = distances[p] + 1
					queue = append(queue, q)
				}
			}
		}
		label := func(p point) int {
			xx, yy := mod(p.x, n), mod(p.y, n)
			tx, ty := (p.x-xx)/n, (p.y-yy)/n
			cx, cy := max(-k, min(k, tx)), max(-k, min(k, ty))
			d, ok := distances[point{cx*n + xx, cy*n + yy}]
			if !ok {
				return -1
			}
			return d + n*int(abs(int64(tx-cx))+abs(int64(ty-cy)))
		}
		valid := true
		for ty := -k - 1; ty <= k+1; ty++ {
			for tx := -k - 1; tx <= k+1; tx++ {
				for yy := 0; yy < n; yy++ {
					for xx := 0; xx < n; xx++ {
						if g[yy][xx] == '#' {
							continue
						}
						p := point{tx*n + xx, ty*n + yy}
						d := label(p)
						descending := p == start && d == 0
						for _, dir := range dirs {
							q := add(p, dir)
							if g[mod(q.y, n)][mod(q.x, n)] == '#' {
								continue
							}
							v := label(q)
							if d < 0 {
								valid = valid && v < 0
							} else {
								valid = valid && v >= 0 && abs(int64(v-d)) <= 1
								descending = descending || (d > 0 && v == d-1)
							}
						}
						if d >= 0 {
							valid = valid && descending
						}
					}
				}
			}
		}
		if !valid {
			continue
		}
		total := int64(0)
		for ty := -k; ty <= k; ty++ {
			for tx := -k; tx <= k; tx++ {
				dimensions := 0
				if int(abs(int64(tx))) == k {
					dimensions++
				}
				if int(abs(int64(ty))) == k {
					dimensions++
				}
				for y := 0; y < n; y++ {
					for x := 0; x < n; x++ {
						d, ok := distances[point{tx*n + x, ty*n + y}]
						if !ok || d > steps {
							continue
						}
						if dimensions == 0 {
							if (steps-d)%2 == 0 {
								total++
							}
							continue
						}
						limit := int64((steps - d) / n)
						first, stride := int64((steps-d)%2), int64(2)
						if n%2 == 0 {
							if (steps-d)%2 != 0 {
								continue
							}
							first, stride = 0, 1
						}
						count := int64(0)
						if limit >= first {
							count = (limit-first)/stride + 1
						}
						if dimensions == 1 {
							total += count
						} else {
							total += count*(first+1) + stride*count*(count-1)/2
						}
					}
				}
			}
		}
		return total
	}
	return gardenWalk(g, start, steps, infinite)
}
func bricks(s string, part int) int64 {
	bs := [][]int64{}
	for _, l := range lines(s) {
		b := nums(l)
		must(len(b) == 6 && b[0] <= b[3] && b[1] <= b[4] && b[2] >= 1 && b[2] <= b[5])
		bs = append(bs, b)
	}
	sort.SliceStable(bs, func(i, j int) bool { return bs[i][2] < bs[j][2] })
	type topCell struct {
		height int64
		b      int
	}
	top := map[[2]int64]topCell{}
	parents := make([]map[int]bool, len(bs))
	children := make([][]int, len(bs))
	for i, b := range bs {
		cells := [][2]int64{}
		height := int64(0)
		for x := b[0]; x <= b[3]; x++ {
			for y := b[1]; y <= b[4]; y++ {
				cell := [2]int64{x, y}
				cells = append(cells, cell)
				height = max(height, top[cell].height)
			}
		}
		ps := map[int]bool{}
		for _, cell := range cells {
			if v, ok := top[cell]; ok && v.height == height {
				ps[v.b] = true
			}
		}
		parents[i] = ps
		for p := range ps {
			children[p] = append(children[p], i)
		}
		for _, cell := range cells {
			top[cell] = topCell{height + b[5] - b[2] + 1, i}
		}
	}
	total := int64(0)
	for i := range bs {
		if part == 1 {
			safe := true
			for _, c := range children[i] {
				safe = safe && len(parents[c]) > 1
			}
			if safe {
				total++
			}
			continue
		}
		fallen := map[int]bool{i: true}
		queue := append([]int{}, children[i]...)
		for head := 0; head < len(queue); head++ {
			b := queue[head]
			if fallen[b] {
				continue
			}
			all := true
			for p := range parents[b] {
				all = all && fallen[p]
			}
			if all {
				fallen[b] = true
				queue = append(queue, children[b]...)
			}
		}
		total += int64(len(fallen) - 1)
	}
	return total
}
func hike(s string, part int) int64 {
	g := grid(s)
	start, end := point{strings.Index(g[0], "."), 0}, point{strings.Index(g[len(g)-1], "."), len(g) - 1}
	cells := map[point]bool{}
	for y, r := range g {
		for x, c := range []byte(r) {
			if c != '#' {
				cells[point{x, y}] = true
			}
		}
	}
	neighbours := func(p point, slopes bool) []point {
		ds := []int{0, 1, 2, 3}
		d := strings.IndexByte(">v<^", g[p.y][p.x])
		if slopes && d >= 0 {
			ds = []int{d}
		}
		out := []point{}
		for _, nd := range ds {
			q := add(p, dirs[nd])
			if cells[q] {
				out = append(out, q)
			}
		}
		return out
	}
	nodes := map[point]bool{start: true, end: true}
	for p := range cells {
		if len(neighbours(p, false)) != 2 {
			nodes[p] = true
		}
	}
	type edge struct {
		p point
		d int64
	}
	graph := map[point][]edge{}
	for node := range nodes {
		for _, next := range neighbours(node, part == 1) {
			previous, current := node, next
			distance := int64(1)
			seen := map[point]bool{node: true}
			for !nodes[current] {
				if seen[current] {
					break
				}
				seen[current] = true
				exits := []point{}
				for _, q := range neighbours(current, part == 1) {
					if q != previous {
						exits = append(exits, q)
					}
				}
				if len(exits) != 1 {
					break
				}
				previous, current = current, exits[0]
				distance++
			}
			if nodes[current] && current != node {
				graph[node] = append(graph[node], edge{current, distance})
			}
		}
	}
	visited := map[point]bool{start: true}
	var longest func(point) int64
	longest = func(node point) int64 {
		if node == end {
			return 0
		}
		best := int64(-1)
		for _, e := range graph[node] {
			if visited[e.p] {
				continue
			}
			visited[e.p] = true
			tail := longest(e.p)
			delete(visited, e.p)
			if tail >= 0 {
				best = max(best, e.d+tail)
			}
		}
		return best
	}
	answer := longest(start)
	must(answer >= 0)
	return answer
}
func hail(s string) [][]int64 {
	stones := [][]int64{}
	for _, l := range lines(s) {
		v := nums(l)
		must(len(v) == 6)
		stones = append(stones, v)
	}
	return stones
}
func rat(n int64) *big.Rat { return new(big.Rat).SetInt64(n) }
func crossBig(a, b []*big.Int) []*big.Int {
	out := []*big.Int{}
	for i := 0; i < 3; i++ {
		j, k := (i+1)%3, (i+2)%3
		out = append(out, new(big.Int).Sub(new(big.Int).Mul(a[j], b[k]), new(big.Int).Mul(a[k], b[j])))
	}
	return out
}
func Intersections(s string, lo, hi int64) int64 {
	stones := hail(s)
	total := int64(0)
	for i, p := range stones {
		for _, q := range stones[i+1:] {
			det := new(big.Int).Sub(new(big.Int).Mul(bi(p[3]), bi(q[4])), new(big.Int).Mul(bi(p[4]), bi(q[3])))
			if det.Sign() == 0 {
				continue
			}
			dx, dy := new(big.Int).Sub(bi(q[0]), bi(p[0])), new(big.Int).Sub(bi(q[1]), bi(p[1]))
			tn := new(big.Int).Sub(new(big.Int).Mul(dx, bi(q[4])), new(big.Int).Mul(dy, bi(q[3])))
			un := new(big.Int).Sub(new(big.Int).Mul(dx, bi(p[4])), new(big.Int).Mul(dy, bi(p[3])))
			t, u := new(big.Rat).SetFrac(tn, det), new(big.Rat).SetFrac(un, det)
			ok := t.Sign() >= 0 && u.Sign() >= 0
			for k := 0; k < 2; k++ {
				value := new(big.Rat).Add(rat(p[k]), new(big.Rat).Mul(t, rat(p[k+3])))
				ok = ok && value.Cmp(rat(lo)) >= 0 && value.Cmp(rat(hi)) <= 0
			}
			if ok {
				total++
			}
		}
	}
	return total
}
func rock(s string) *big.Int {
	raw := hail(s)
	stones := [][]*big.Int{}
	for _, v := range raw {
		row := []*big.Int{}
		for _, n := range v {
			row = append(row, bi(n))
		}
		stones = append(stones, row)
	}
	p, v := stones[0][:3], stones[0][3:]
	basis := map[int][]*big.Rat{}
	for _, stone := range stones[1:] {
		q, w := stone[:3], stone[3:]
		dv, dp := []*big.Int{}, []*big.Int{}
		for i := 0; i < 3; i++ {
			dv = append(dv, new(big.Int).Sub(v[i], w[i]))
			dp = append(dp, new(big.Int).Sub(p[i], q[i]))
		}
		a, b := crossBig(p, v), crossBig(q, w)
		rhs := []*big.Int{}
		for i := 0; i < 3; i++ {
			rhs = append(rhs, new(big.Int).Sub(a[i], b[i]))
		}
		cols := [][]*big.Int{}
		for i := 0; i < 6; i++ {
			unit := []*big.Int{bi(0), bi(0), bi(0)}
			unit[i%3] = bi(1)
			if i < 3 {
				cols = append(cols, crossBig(unit, dv))
			} else {
				cols = append(cols, crossBig(dp, unit))
			}
		}
		for c := 0; c < 3; c++ {
			row := []*big.Rat{}
			for _, col := range cols {
				row = append(row, new(big.Rat).SetInt(col[c]))
			}
			row = append(row, new(big.Rat).SetInt(rhs[c]))
			for pivot := 0; pivot < 6; pivot++ {
				known, ok := basis[pivot]
				if !ok {
					continue
				}
				factor := new(big.Rat).Set(row[pivot])
				for j := 0; j < 7; j++ {
					row[j].Sub(row[j], new(big.Rat).Mul(factor, known[j]))
				}
			}
			pivot := -1
			for j := 0; j < 6; j++ {
				if row[j].Sign() != 0 {
					pivot = j
					break
				}
			}
			if pivot < 0 {
				must(row[6].Sign() == 0)
				continue
			}
			factor := new(big.Rat).Set(row[pivot])
			for j := 0; j < 7; j++ {
				row[j].Quo(row[j], factor)
			}
			basis[pivot] = row
		}
	}
	must(len(basis) == 6)
	answer := make([]*big.Rat, 6)
	for i := 5; i >= 0; i-- {
		answer[i] = new(big.Rat).Set(basis[i][6])
		for j := i + 1; j < 6; j++ {
			answer[i].Sub(answer[i], new(big.Rat).Mul(basis[i][j], answer[j]))
		}
	}
	for _, stone := range raw {
		t := rat(0)
		for i := 0; i < 3; i++ {
			if answer[i+3].Cmp(rat(stone[i+3])) != 0 {
				t.Quo(new(big.Rat).Sub(answer[i], rat(stone[i])), new(big.Rat).Sub(rat(stone[i+3]), answer[i+3]))
				break
			}
		}
		must(t.Sign() >= 0)
		for i := 0; i < 3; i++ {
			left := new(big.Rat).Add(answer[i], new(big.Rat).Mul(t, answer[i+3]))
			right := new(big.Rat).Add(rat(stone[i]), new(big.Rat).Mul(t, rat(stone[i+3])))
			must(left.Cmp(right) == 0)
		}
	}
	sum := new(big.Rat).Add(new(big.Rat).Add(answer[0], answer[1]), answer[2])
	must(sum.IsInt())
	return new(big.Int).Set(sum.Num())
}
func cut(s string) int64 {
	edges := map[[2]string]bool{}
	names := map[string]bool{}
	for _, l := range lines(s) {
		f := strings.Split(l, ":")
		for _, b := range strings.Fields(f[1]) {
			a := f[0]
			if a == b {
				continue
			}
			names[a], names[b] = true, true
			if a > b {
				a, b = b, a
			}
			edges[[2]string{a, b}] = true
		}
	}
	ns := []string{}
	for n := range names {
		ns = append(ns, n)
	}
	sort.Strings(ns)
	index := map[string]int{}
	for i, n := range ns {
		index[n] = i
	}
	n := len(ns)
	must(n > 1)
	weights := make([][]int64, n)
	sizes := make([]int64, n)
	vertices := []int{}
	for i := range ns {
		weights[i] = make([]int64, n)
		sizes[i] = 1
		vertices = append(vertices, i)
	}
	for e := range edges {
		a, b := index[e[0]], index[e[1]]
		weights[a][b]++
		weights[b][a]++
	}
	best, answer := int64(1<<62), int64(0)
	for len(vertices) > 1 {
		used := map[int]bool{}
		connection := make([]int64, n)
		previous := -1
		for phase := 0; phase < len(vertices); phase++ {
			selected := -1
			for _, v := range vertices {
				if !used[v] && (selected < 0 || connection[v] > connection[selected]) {
					selected = v
				}
			}
			used[selected] = true
			if phase == len(vertices)-1 {
				if connection[selected] < best {
					best = connection[selected]
					answer = sizes[selected] * (int64(n) - sizes[selected])
				}
				next := []int{}
				for _, v := range vertices {
					if v == selected {
						continue
					}
					next = append(next, v)
					if v != previous {
						weights[previous][v] += weights[selected][v]
						weights[v][previous] = weights[previous][v]
					}
				}
				sizes[previous] += sizes[selected]
				vertices = next
				break
			}
			previous = selected
			for _, v := range vertices {
				if !used[v] {
					connection[v] += weights[selected][v]
				}
			}
		}
	}
	return answer
}
