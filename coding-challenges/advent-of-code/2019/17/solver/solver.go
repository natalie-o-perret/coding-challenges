package solver

import (
	"fmt"
	ic "github.com/natalie-o-perret/coding-challenges/advent-of-code/2019/intcode"
	"sort"
	"strconv"
	"strings"
)

type point struct{ x, y int }

var directions = []point{{0, -1}, {1, 0}, {0, 1}, {-1, 0}}

func add(p, d point) point { return point{p.x + d.x, p.y + d.y} }
func ParseMap(text string) (map[point]bool, point, int) {
	rows := strings.Split(strings.TrimRight(text, "\n"), "\n")
	if len(rows) == 0 || len(rows[0]) == 0 {
		panic("Invalid map shape")
	}
	s := map[point]bool{}
	var p point
	direction, robots := 0, 0
	for y, row := range rows {
		if len(row) != len(rows[0]) {
			panic("Invalid map shape")
		}
		for x, c := range []byte(row) {
			if !strings.ContainsRune(".#^>v<", rune(c)) {
				panic("Invalid map tile")
			}
			if c != '.' {
				s[point{x, y}] = true
			}
			if d := strings.IndexByte("^>v<", c); d >= 0 {
				p = point{x, y}
				direction = d
				robots++
			}
		}
	}
	if robots != 1 {
		panic("Expected one robot")
	}
	return s, p, direction
}
func camera(program []int64) (map[point]bool, point, int) {
	values := ic.Execute(program, nil)
	var text strings.Builder
	for _, v := range values {
		if v < 0 || v > 127 {
			panic("Invalid camera output")
		}
		text.WriteByte(byte(v))
	}
	return ParseMap(text.String())
}
func Alignment(s map[point]bool) int {
	total := 0
	for p := range s {
		cross := true
		for _, d := range directions {
			if !s[add(p, d)] {
				cross = false
				break
			}
		}
		if cross {
			total += p.x * p.y
		}
	}
	return total
}
func clone(s map[point]bool) map[point]bool {
	r := make(map[point]bool, len(s))
	for p := range s {
		r[p] = true
	}
	return r
}

type candidate struct {
	tokens  []string
	p       point
	d       int
	visited map[point]bool
}
type Movement struct {
	main     []int
	routines [][]string
}

func apply(s map[point]bool, p point, d int, visited map[point]bool, tokens []string) *candidate {
	visited = clone(visited)
	for _, token := range tokens {
		if token == "L" || token == "R" {
			if token == "R" {
				d = (d + 1) % 4
			} else {
				d = (d + 3) % 4
			}
			continue
		}
		count, err := strconv.Atoi(token)
		if err != nil || count <= 0 {
			return nil
		}
		for n := 0; n < count; n++ {
			p = add(p, directions[d])
			if !s[p] {
				return nil
			}
			visited[p] = true
		}
	}
	return &candidate{tokens, p, d, visited}
}
func candidates(s map[point]bool, p point, d int, visited map[point]bool, tokens []string) []candidate {
	var result []candidate
	for k, turn := range []string{"L", "R"} {
		change := 3
		if k == 1 {
			change = 1
		}
		direction := (d + change) % 4
		delta := directions[direction]
		q, covered, count := p, clone(visited), 0
		for s[add(q, delta)] {
			q = add(q, delta)
			count++
			covered[q] = true
			following := append(append([]string{}, tokens...), turn, strconv.Itoa(count))
			if len(strings.Join(following, ",")) > 20 {
				break
			}
			turnable := s[add(q, directions[(direction+1)%4])] || s[add(q, directions[(direction+3)%4])]
			if turnable || len(covered) == len(s) {
				result = append(result, candidate{following, q, direction, clone(covered)})
				result = append(result, candidates(s, q, direction, covered, following)...)
			}
		}
	}
	return result
}
func genericCandidates(s map[point]bool, p point, d int, visited map[point]bool, tokens []string) []candidate {
	var actions []candidate
	last := ""
	if len(tokens) > 0 {
		last = tokens[len(tokens)-1]
	}
	if last != "R" && !(len(tokens) >= 2 && tokens[len(tokens)-1] == "L" && tokens[len(tokens)-2] == "L") {
		actions = append(actions, candidate{[]string{"L"}, p, (d + 3) % 4, visited})
	}
	if last != "L" && last != "R" {
		actions = append(actions, candidate{[]string{"R"}, p, (d + 1) % 4, visited})
	}
	if len(tokens) == 0 || last == "L" || last == "R" {
		q, covered, count := p, clone(visited), 0
		for s[add(q, directions[d])] {
			q = add(q, directions[d])
			count++
			covered[q] = true
			actions = append(actions, candidate{[]string{strconv.Itoa(count)}, q, d, clone(covered)})
		}
	}
	var result []candidate
	for _, action := range actions {
		following := append(append([]string{}, tokens...), action.tokens...)
		if len(strings.Join(following, ",")) > 20 {
			continue
		}
		action.tokens = following
		if len(action.visited) == len(s) {
			return []candidate{action}
		}
		result = append(result, action)
		children := genericCandidates(s, action.p, action.d, action.visited, following)
		for _, child := range children {
			if len(child.visited) == len(s) {
				return []candidate{child}
			}
		}
		result = append(result, children...)
	}
	return result
}
func Validate(s map[point]bool, start point, d int, m *Movement) {
	if len(m.main) == 0 || len(m.main) > 10 || len(m.routines) != 3 {
		panic("Invalid movement routines")
	}
	for _, r := range m.routines {
		if len(r) == 0 || len(strings.Join(r, ",")) > 20 {
			panic("Invalid movement routine")
		}
	}
	var tokens []string
	for _, i := range m.main {
		if i < 0 || i > 2 {
			panic("Invalid main routine")
		}
		tokens = append(tokens, m.routines[i]...)
	}
	c := apply(s, start, d, map[point]bool{start: true}, tokens)
	if c == nil || len(c.visited) != len(s) {
		panic("Route does not cover scaffold")
	}
}
func Plan(s map[point]bool, start point, direction int) *Movement {
	generic := false
	var search func(point, int, map[point]bool, [][]string, []int) *Movement
	search = func(p point, d int, visited map[point]bool, routines [][]string, main []int) *Movement {
		if len(visited) == len(s) && len(routines) > 0 {
			r := append([][]string{}, routines...)
			for len(r) < 3 {
				r = append(r, r[0])
			}
			return &Movement{main, r}
		}
		if len(main) >= 10 {
			return nil
		}
		for i, r := range routines {
			c := apply(s, p, d, visited, r)
			if c != nil && (c.p != p || c.d != d || len(c.visited) != len(visited)) {
				next := append(append([]int{}, main...), i)
				if answer := search(c.p, c.d, c.visited, routines, next); answer != nil {
					return answer
				}
			}
		}
		if len(routines) < 3 {
			var options []candidate
			if generic {
				options = genericCandidates(s, p, d, visited, nil)
			} else {
				options = candidates(s, p, d, visited, nil)
			}
			sort.Slice(options, func(i, j int) bool {
				a, b := options[i], options[j]
				if len(a.visited) != len(b.visited) {
					return len(a.visited) > len(b.visited)
				}
				ta, tb := strings.Join(a.tokens, ","), strings.Join(b.tokens, ",")
				if len(ta) != len(tb) {
					return len(ta) > len(tb)
				}
				return ta < tb
			})
			for _, c := range options {
				duplicate := false
				for _, r := range routines {
					if strings.Join(r, ",") == strings.Join(c.tokens, ",") {
						duplicate = true
						break
					}
				}
				if duplicate || (c.p == p && c.d == d && len(c.visited) == len(visited)) {
					continue
				}
				nextR := append(append([][]string{}, routines...), c.tokens)
				nextM := append(append([]int{}, main...), len(routines))
				if answer := search(c.p, c.d, c.visited, nextR, nextM); answer != nil {
					return answer
				}
			}
		}
		return nil
	}
	m := search(start, direction, map[point]bool{start: true}, nil, nil)
	if m == nil {
		generic = true
		m = search(start, direction, map[point]bool{start: true}, nil, nil)
	}
	if m == nil {
		panic("No covering route fits movement limits")
	}
	Validate(s, start, direction, m)
	return m
}
func Solve(text string, part int) string {
	program := ic.Parse(text)
	s, p, d := camera(program)
	if part == 1 {
		return fmt.Sprint(Alignment(s))
	}
	m := Plan(s, p, d)
	var main []string
	for _, i := range m.main {
		main = append(main, string(rune('A'+i)))
	}
	var routines []string
	for _, r := range m.routines {
		routines = append(routines, strings.Join(r, ","))
	}
	commands := strings.Join(main, ",") + "\n" + strings.Join(routines, "\n") + "\nn\n"
	var input []int64
	for _, c := range commands {
		input = append(input, int64(c))
	}
	program[0] = 2
	output := ic.Execute(program, input)
	if len(output) == 0 || output[len(output)-1] <= 255 {
		panic("No dust output")
	}
	return fmt.Sprint(output[len(output)-1])
}
func SelfTest() {
	s, _, _ := ParseMap("..#..........\n..#..........\n#######...###\n#.#...#...#.#\n#############\n..#...#...#..\n..#####...^..\n")
	if Alignment(s) != 76 {
		panic("Alignment assertion failed")
	}
	for _, text := range []string{"..#\n..#\n^##\n", "##^##\n#.#.#\n#####\n", "#\n#\n^\n", ".#.\n#^#\n"} {
		s, p, d := ParseMap(text)
		Validate(s, p, d, Plan(s, p, d))
	}
	s, p, d := ParseMap("#\n#\n^\n")
	Validate(s, p, d, &Movement{[]int{0}, [][]string{{"2", "L"}, {"2", "L"}, {"2", "L"}}})
	back := apply(s, p, d, map[point]bool{p: true}, []string{"2", "L", "L", "2"})
	if back == nil || back.p != p {
		panic("U-turn assertion failed")
	}
}
