package main

import (
	"container/heap"
	"fmt"
	"os"
	"regexp"
	"slices"
	"strings"
)

type rule struct{ left, right []string }
type rawRule struct{ left, right string }

var atomPattern = regexp.MustCompile(`[A-Z][a-z]?|e`)
var moleculePattern = regexp.MustCompile(`^[A-Za-z0-9]+$`)

func atoms(text string) []string {
	tokens := atomPattern.FindAllString(text, -1)
	if len(tokens) == 0 || strings.Join(tokens, "") != text {
		return nil
	}
	return tokens
}

func parse(text string) ([]rawRule, string) {
	sections := strings.Split(strings.ReplaceAll(strings.TrimSpace(text), "\r\n", "\n"), "\n\n")
	if len(sections) != 2 || !moleculePattern.MatchString(sections[1]) {
		panic("Expected rules, a blank line, and one molecule")
	}
	var rules []rawRule
	for _, line := range strings.Split(sections[0], "\n") {
		sides := strings.Split(line, " => ")
		if len(sides) != 2 || !moleculePattern.MatchString(sides[0]) || !moleculePattern.MatchString(sides[1]) {
			panic("Invalid replacement rule")
		}
		rules = append(rules, rawRule{sides[0], sides[1]})
	}
	return rules, sections[1]
}

func replacements(word, left, right []string) [][]string {
	var results [][]string
	for i := 0; i+len(left) <= len(word); i++ {
		if slices.Equal(word[i:i+len(left)], left) {
			next := append(slices.Clone(word[:i]), right...)
			results = append(results, append(next, word[i+len(left):]...))
		}
	}
	return results
}

type state struct {
	word           string
	cost, priority int
}
type frontier []state

func (q frontier) Len() int           { return len(q) }
func (q frontier) Less(i, j int) bool { return q[i].priority < q[j].priority }
func (q frontier) Swap(i, j int)      { q[i], q[j] = q[j], q[i] }
func (q *frontier) Push(value any)    { *q = append(*q, value.(state)) }
func (q *frontier) Pop() any          { old := *q; last := old[len(old)-1]; *q = old[:len(old)-1]; return last }

func reverseSearch(rules []rawRule, target string) int {
	shrink := 1
	for _, r := range rules {
		if len(r.right) < len(r.left) {
			panic("Raw-string search requires nonshrinking rules")
		}
		shrink = max(shrink, len(r.right)-len(r.left))
	}
	heuristic := func(word string) int { return (len(word) - 1 + shrink - 1) / shrink }
	q := &frontier{{target, 0, heuristic(target)}}
	best := map[string]int{target: 0}
	for q.Len() > 0 {
		current := heap.Pop(q).(state)
		if best[current.word] != current.cost {
			continue
		}
		if current.word == "e" {
			return current.cost
		}
		for _, r := range rules {
			for i := 0; i+len(r.right) <= len(current.word); i++ {
				if !strings.HasPrefix(current.word[i:], r.right) {
					continue
				}
				key := current.word[:i] + r.left + current.word[i+len(r.right):]
				old, ok := best[key]
				if !ok || current.cost+1 < old {
					best[key] = current.cost + 1
					heap.Push(q, state{key, current.cost + 1, current.cost + 1 + heuristic(key)})
				}
			}
		}
	}
	return -1
}

type production struct{ parent, sibling, weight int }

func relax(costs map[int]int, symbol, cost int) {
	old, ok := costs[symbol]
	if !ok || cost < old {
		costs[symbol] = cost
	}
}

func chartMinimum(rules []rule, target []string) int {
	ids := map[string]int{"e": 0}
	add := func(tokens []string) {
		for _, s := range tokens {
			if _, ok := ids[s]; !ok {
				ids[s] = len(ids)
			}
		}
	}
	add(target)
	for _, r := range rules {
		add(r.left)
		add(r.right)
	}
	size := len(ids)
	units := map[int][]int{}
	binary := map[int][]production{}
	for _, r := range rules {
		parent := ids[r.left[0]]
		children := make([]int, len(r.right))
		for i, s := range r.right {
			children[i] = ids[s]
		}
		if len(children) == 1 {
			units[children[0]] = append(units[children[0]], parent)
		} else {
			for i := 0; i < len(children)-2; i++ {
				weight := 0
				if i == 0 {
					weight = 1
				}
				binary[children[i]] = append(binary[children[i]], production{parent, size, weight})
				parent = size
				size++
			}
			weight := 0
			if len(children) == 2 {
				weight = 1
			}
			child := children[len(children)-2]
			binary[child] = append(binary[child], production{parent, children[len(children)-1], weight})
		}
	}
	// Unit closure handles cycles. Only one binarised edge costs a rewrite.
	ancestors := make([]map[int]int, size)
	for child := 0; child < size; child++ {
		costs := map[int]int{child: 0}
		q := []int{child}
		for head := 0; head < len(q); head++ {
			current := q[head]
			for _, parent := range units[current] {
				if _, ok := costs[parent]; !ok {
					costs[parent] = costs[current] + 1
					q = append(q, parent)
				}
			}
		}
		ancestors[child] = costs
	}
	n := len(target)
	chart := make([][]map[int]int, n)
	for i := range chart {
		chart[i] = make([]map[int]int, n+1)
	}
	for length := 1; length <= n; length++ {
		for start := 0; start+length <= n; start++ {
			end := start + length
			cell := map[int]int{}
			if length == 1 {
				cell[ids[target[start]]] = 0
			}
			for split := start + 1; split < end; split++ {
				for child, cost := range chart[start][split] {
					for _, p := range binary[child] {
						if other, ok := chart[split][end][p.sibling]; ok {
							relax(cell, p.parent, cost+other+p.weight)
						}
					}
				}
			}
			base := make(map[int]int, len(cell))
			for child, cost := range cell {
				base[child] = cost
			}
			for child, cost := range base {
				for parent, weight := range ancestors[child] {
					relax(cell, parent, cost+weight)
				}
			}
			chart[start][end] = cell
		}
	}
	if answer, ok := chart[0][n][ids["e"]]; ok {
		return answer
	}
	return -1
}

func solve(text string) int {
	rules, target := parse(text)
	tokenTarget := atoms(target)
	safe := tokenTarget != nil
	var tokenRules []rule
	symbols := slices.Clone(tokenTarget)
	for _, r := range rules {
		left, right := atoms(r.left), atoms(r.right)
		if len(left) != 1 || right == nil {
			safe = false
		}
		tokenRules = append(tokenRules, rule{left, right})
		symbols = append(symbols, right...)
	}
	for _, r := range rules {
		for _, atom := range symbols {
			if strings.Contains(atom, r.left) && atom != r.left {
				safe = false
			}
		}
		// A two-letter LHS can also straddle X + e.
		if len(r.left) == 2 && r.left[1] == 'e' && slices.Contains(symbols, r.left[:1]) && slices.Contains(symbols, "e") {
			safe = false
		}
	}
	answer := -1
	if safe {
		answer = chartMinimum(tokenRules, tokenTarget)
	} else {
		answer = reverseSearch(rules, target)
	}
	if answer < 0 {
		panic("Molecule cannot be derived from e")
	}
	return answer
}
func check(ok bool) {
	if !ok {
		panic("Self-check failed")
	}
}

func main() {
	sample := "H => HO\nH => OH\nO => HH\ne => H\ne => O\n\n"
	check(solve(sample+"HOH") == 3 && solve(sample+"HOHOHO") == 6)
	check(solve("e => AB\nAB => ABA\n\nABA") == 2)
	check(solve("e => ABCD\n\nABCD") == 1)
	check(solve("e => He\nH => HO\n\nHOe") == 2)
	check(solve("e => H2O\nH => OO\n\nOO2O") == 2)
	check(solve("e => BH\nB => H\nH => e\nHe => ZZ\n\nZZ") == 4)
	var choices []rule
	for _, r := range [][2]string{{"e", "A"}, {"e", "B"}, {"A", "AA"}, {"A", "B"}, {"B", "AB"}, {"B", "A"}} {
		choices = append(choices, rule{atoms(r[0]), atoms(r[1])})
	}
	// Every subset, including unit cycles and unreachable words, checked against BFS.
	for mask := 0; mask < 64; mask++ {
		var rules []rule
		for i, r := range choices {
			if mask&(1<<i) != 0 {
				rules = append(rules, r)
			}
		}
		distances := map[string]int{"e": 0}
		q := [][]string{{"e"}}
		for head := 0; head < len(q); head++ {
			word := q[head]
			for _, r := range rules {
				for _, next := range replacements(word, r.left, r.right) {
					key := strings.Join(next, " ")
					if _, ok := distances[key]; len(next) <= 3 && !ok {
						distances[key] = distances[strings.Join(word, " ")] + 1
						q = append(q, next)
					}
				}
			}
		}
		for length := 1; length <= 3; length++ {
			for bits := 0; bits < 1<<length; bits++ {
				word := make([]string, length)
				for i := range word {
					if bits&(1<<i) == 0 {
						word[i] = "A"
					} else {
						word[i] = "B"
					}
				}
				expected, ok := distances[strings.Join(word, " ")]
				if !ok {
					expected = -1
				}
				check(chartMinimum(rules, word) == expected)
			}
		}
	}
	input, err := os.ReadFile("../input.txt")
	if err != nil {
		panic(err)
	}
	fmt.Printf("Go: %d\n", solve(string(input)))
}
