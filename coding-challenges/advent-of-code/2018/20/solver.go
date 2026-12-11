package puzzle

import (
	"strings"
)

type point struct{ x, y int }
type frame struct{ start, ends map[point]bool }

func copySet(s map[point]bool) map[point]bool {
	r := map[point]bool{}
	for p := range s {
		r[p] = true
	}
	return r
}
func Solve(source string, threshold int) (int, int) {
	text := strings.TrimSpace(source)
	if len(text) < 2 || text[0] != '^' || text[len(text)-1] != '$' {
		panic("Missing anchors")
	}
	graph := map[point]map[point]bool{}
	current := map[point]bool{{0, 0}: true}
	stack := []frame{}
	edge := func(p, q point) {
		if graph[p] == nil {
			graph[p] = map[point]bool{}
		}
		graph[p][q] = true
	}
	for _, c := range text[1 : len(text)-1] {
		switch c {
		case 'N', 'E', 'S', 'W':
			d := map[rune]point{'N': {0, -1}, 'S': {0, 1}, 'E': {1, 0}, 'W': {-1, 0}}[c]
			next := map[point]bool{}
			for p := range current {
				q := point{p.x + d.x, p.y + d.y}
				edge(p, q)
				edge(q, p)
				next[q] = true
			}
			current = next
		case '(':
			stack = append(stack, frame{copySet(current), map[point]bool{}})
		case '|':
			if len(stack) == 0 {
				panic("Unexpected alternative")
			}
			f := &stack[len(stack)-1]
			for p := range current {
				f.ends[p] = true
			}
			current = copySet(f.start)
		case ')':
			if len(stack) == 0 {
				panic("Unexpected close")
			}
			f := stack[len(stack)-1]
			stack = stack[:len(stack)-1]
			for p := range f.ends {
				current[p] = true
			}
		default:
			panic("Invalid expression")
		}
	}
	if len(stack) > 0 {
		panic("Unclosed group")
	}
	dist := map[point]int{{0, 0}: 0}
	queue := []point{{0, 0}}
	maximum, count := 0, 0
	for i := 0; i < len(queue); i++ {
		p := queue[i]
		maximum = max(maximum, dist[p])
		if dist[p] >= threshold {
			count++
		}
		for q := range graph[p] {
			if _, ok := dist[q]; !ok {
				dist[q] = dist[p] + 1
				queue = append(queue, q)
			}
		}
	}
	return maximum, count
}
func Check() {
	a, _ := Solve("^WNE$", 1000)
	b, _ := Solve("^ENWWW(NEEE|SSE(EE|N))$", 1000)
	c, d := Solve("^N(E|W)N$", 2)
	e, _ := Solve("^N(E|)N$", 1000)
	f, g := Solve("^(E|NNNN)SSSS$", 1000)
	h, i := Solve("^"+strings.Repeat("E", 1001)+"$", 1000)
	if a != 3 || b != 10 || c != 3 || d != 4 || e != 3 || f != 5 || g != 0 || h != 1001 || i != 2 {
		panic("Self-check failed")
	}
}
