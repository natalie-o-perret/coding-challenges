package puzzle

import (
	"container/heap"
	"strconv"
	"strings"
)

type point struct{ x, y int }
type state struct{ x, y, tool int }
type item struct {
	p state
	t int
}
type queue []item

func (q queue) Len() int           { return len(q) }
func (q queue) Less(i, j int) bool { return q[i].t < q[j].t }
func (q queue) Swap(i, j int)      { q[i], q[j] = q[j], q[i] }
func (q *queue) Push(v any)        { *q = append(*q, v.(item)) }
func (q *queue) Pop() any          { a := *q; v := a[len(a)-1]; *q = a[:len(a)-1]; return v }
func solve(source string, riskOnly bool) (int, int) {
	lines := strings.Split(strings.TrimSpace(source), "\n")
	if len(lines) != 2 || !strings.HasPrefix(lines[0], "depth: ") || !strings.HasPrefix(lines[1], "target: ") {
		panic("Invalid cave")
	}
	parse := func(s string) int {
		v, e := strconv.Atoi(strings.TrimSpace(s))
		if e != nil || v < 0 {
			panic("Invalid number")
		}
		return v
	}
	depth := parse(lines[0][7:])
	coords := strings.Split(lines[1][8:], ",")
	if len(coords) != 2 {
		panic("Invalid target")
	}
	tx, ty := parse(coords[0]), parse(coords[1])
	cache := map[point]int{}
	var erode func(int, int) int
	erode = func(x, y int) int {
		p := point{x, y}
		if v, ok := cache[p]; ok {
			return v
		}
		geo := 0
		if (x == 0 && y == 0) || (x == tx && y == ty) {
		} else if y == 0 {
			geo = (x % 20183) * 16807
		} else if x == 0 {
			geo = (y % 20183) * 48271
		} else {
			geo = erode(x-1, y) * erode(x, y-1)
		}
		v := (geo + depth%20183) % 20183
		cache[p] = v
		return v
	}
	region := func(x, y int) int { return erode(x, y) % 3 }
	risk := 0
	for y := 0; y <= ty; y++ {
		for x := 0; x <= tx; x++ {
			risk += region(x, y)
		}
	}
	if riskOnly {
		return risk, 0
	}
	if region(0, 0) == 1 {
		panic("Torch forbidden at endpoint")
	}
	dist := map[state]int{{0, 0, 1}: 0}
	q := &queue{{state{0, 0, 1}, 0}}
	heap.Init(q)
	for q.Len() > 0 {
		v := heap.Pop(q).(item)
		p, t := v.p, v.t
		if dist[p] != t {
			continue
		}
		if p == (state{tx, ty, 1}) {
			return risk, t
		}
		offer := func(n state, cost int) {
			value := t + cost
			if old, ok := dist[n]; !ok || value < old {
				dist[n] = value
				heap.Push(q, item{n, value})
			}
		}
		offer(state{p.x, p.y, 3 - region(p.x, p.y) - p.tool}, 7)
		for _, n := range []point{{p.x - 1, p.y}, {p.x + 1, p.y}, {p.x, p.y - 1}, {p.x, p.y + 1}} {
			if n.x >= 0 && n.y >= 0 && region(n.x, n.y) != p.tool {
				offer(state{n.x, n.y, p.tool}, 1)
			}
		}
	}
	panic("Unreachable target")
}
func Solve(source string) (int, int) { return solve(source, false) }
func Risk(source string) int         { a, _ := solve(source, true); return a }
func Check() {
	a, b := Solve("depth: 510\ntarget: 10,10")
	c, d := Solve("depth: 0\ntarget: 0,0")
	e, f := Solve("depth: 2\ntarget: 1,1")
	g, h := Solve("depth: 27\ntarget: 2,5")
	if Risk("depth: 1\ntarget: 0,0") != 1 || a != 114 || b != 45 || c != 0 || d != 0 || e != 6 || f != 2 || g != 11 || h != 9 {
		panic("Self-check failed")
	}
}
