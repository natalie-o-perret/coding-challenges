package maze

import (
	"container/heap"
	"strings"
)

type point struct{ x, y int }
type state struct {
	p point
	d int
}
type item struct {
	s state
	n int64
}
type queue []item

func (q queue) Len() int           { return len(q) }
func (q queue) Less(i, j int) bool { return q[i].n < q[j].n }
func (q queue) Swap(i, j int)      { q[i], q[j] = q[j], q[i] }
func (q *queue) Push(x any)        { *q = append(*q, x.(item)) }
func (q *queue) Pop() any          { a := *q; x := a[len(a)-1]; *q = a[:len(a)-1]; return x }
func distances(cells map[point]bool, seeds []state, reverse bool) map[state]int64 {
	dist := map[state]int64{}
	q := &queue{}
	for _, s := range seeds {
		dist[s] = 0
		heap.Push(q, item{s, 0})
	}
	for q.Len() > 0 {
		v := heap.Pop(q).(item)
		if dist[v.s] != v.n {
			continue
		}
		s := v.s
		d := []point{{1, 0}, {0, 1}, {-1, 0}, {0, -1}}[s.d]
		sign := 1
		if reverse {
			sign = -1
		}
		for _, next := range []item{{state{s.p, (s.d + 1) % 4}, v.n + 1000}, {state{s.p, (s.d + 3) % 4}, v.n + 1000}, {state{point{s.p.x + sign*d.x, s.p.y + sign*d.y}, s.d}, v.n + 1}} {
			old, ok := dist[next.s]
			if cells[next.s.p] && (!ok || next.n < old) {
				dist[next.s] = next.n
				heap.Push(q, next)
			}
		}
	}
	return dist
}
func Solve(source string, tiles bool) int64 {
	rows := strings.Split(strings.TrimSpace(strings.ReplaceAll(source, "\r\n", "\n")), "\n")
	w := len(rows[0])
	if w == 0 {
		panic("Empty maze")
	}
	cells := map[point]bool{}
	starts, ends := []point{}, []point{}
	for y, row := range rows {
		if len(row) != w {
			panic("Ragged maze")
		}
		for x, c := range row {
			if !strings.ContainsRune("#.SE", c) {
				panic("Invalid cell")
			}
			p := point{x, y}
			if c != '#' {
				cells[p] = true
			}
			if c == 'S' {
				starts = append(starts, p)
			}
			if c == 'E' {
				ends = append(ends, p)
			}
		}
	}
	if len(starts) != 1 || len(ends) != 1 {
		panic("Expected one start and end")
	}
	forward := distances(cells, []state{{starts[0], 0}}, false)
	best := int64(1 << 62)
	seeds := []state{}
	for d := 0; d < 4; d++ {
		s := state{ends[0], d}
		seeds = append(seeds, s)
		if n, ok := forward[s]; ok {
			best = min(best, n)
		}
	}
	if best == 1<<62 {
		panic("No route")
	}
	if !tiles {
		return best
	}
	back := distances(cells, seeds, true)
	found := map[point]bool{}
	for s, n := range forward {
		if b, ok := back[s]; ok && n+b == best {
			found[s.p] = true
		}
	}
	return int64(len(found))
}
