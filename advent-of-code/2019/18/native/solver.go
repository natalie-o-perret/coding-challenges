package solver

import (
	"container/heap"
	"strings"
)

type state struct {
	positions [4]int
	keys      uint32
}
type node struct {
	cost  int
	state state
}
type priority []node

func (q priority) Len() int           { return len(q) }
func (q priority) Less(i, j int) bool { return q[i].cost < q[j].cost }
func (q priority) Swap(i, j int)      { q[i], q[j] = q[j], q[i] }
func (q *priority) Push(x any)        { *q = append(*q, x.(node)) }
func (q *priority) Pop() any          { a := *q; n := a[len(a)-1]; *q = a[:len(a)-1]; return n }

type move struct {
	p     int
	key   uint32
	steps int
}
type cacheKey struct {
	p    int
	keys uint32
}

func reachable(grid []byte, w, h, start int, held uint32) []move {
	q := [][2]int{{start, 0}}
	seen := map[int]bool{start: true}
	var found []move
	for head := 0; head < len(q); head++ {
		p, d := q[head][0], q[head][1]
		x, y := p%w, p/w
		for _, xy := range [][2]int{{x - 1, y}, {x + 1, y}, {x, y - 1}, {x, y + 1}} {
			nx, ny := xy[0], xy[1]
			if nx < 0 || nx >= w || ny < 0 || ny >= h {
				continue
			}
			p := ny*w + nx
			c := grid[p]
			if c == '#' || c >= 'A' && c <= 'Z' && held&(1<<uint(c-'A')) == 0 || seen[p] {
				continue
			}
			seen[p] = true
			var key uint32
			if c >= 'a' && c <= 'z' {
				key = 1 << uint(c-'a')
			}
			if key != 0 && held&key == 0 {
				found = append(found, move{p, key, d + 1})
			} else {
				q = append(q, [2]int{p, d + 1})
			}
		}
	}
	return found
}
func Answer(text string, part2 bool) int {
	rows := strings.Split(strings.ReplaceAll(strings.TrimSpace(text), "\r", ""), "\n")
	w, h := len(rows[0]), len(rows)
	if w == 0 {
		panic("empty maze")
	}
	for _, r := range rows {
		if len(r) != w {
			panic("ragged maze")
		}
		for _, c := range r {
			if c != '#' && c != '.' && c != '@' && !(c >= 'a' && c <= 'z') && !(c >= 'A' && c <= 'Z') {
				panic("invalid cell")
			}
		}
	}
	grid := []byte(strings.Join(rows, ""))
	var starts []int
	for p, c := range grid {
		if c == '@' {
			starts = append(starts, p)
		}
	}
	if part2 && len(starts) == 1 {
		p := starts[0]
		x, y := p%w, p/w
		if x == 0 || x == w-1 || y == 0 || y == h-1 {
			panic("cannot split entrance")
		}
		for dy := -1; dy <= 1; dy++ {
			for dx := -1; dx <= 1; dx++ {
				c := grid[p+dy*w+dx]
				if c != '.' && c != '@' {
					panic("cannot split entrance")
				}
			}
		}
		for _, d := range []int{0, 1, -1, w, -w} {
			grid[p+d] = '#'
		}
		starts = []int{p - w - 1, p - w + 1, p + w - 1, p + w + 1}
	}
	robots := 1
	if part2 {
		robots = 4
	}
	if len(starts) != robots {
		panic("wrong entrance count")
	}
	var goal uint32
	for _, c := range grid {
		if c >= 'a' && c <= 'z' {
			key := uint32(1) << uint(c-'a')
			if goal&key != 0 {
				panic("duplicate key")
			}
			goal |= key
		}
	}
	start := state{}
	copy(start.positions[:], starts)
	best := map[state]int{start: 0}
	q := &priority{{0, start}}
	heap.Init(q)
	cache := map[cacheKey][]move{}
	for q.Len() > 0 {
		n := heap.Pop(q).(node)
		s, d := n.state, n.cost
		if best[s] != d {
			continue
		}
		if s.keys == goal {
			return d
		}
		for r := 0; r < robots; r++ {
			k := cacheKey{s.positions[r], s.keys}
			moves, ok := cache[k]
			if !ok {
				moves = reachable(grid, w, h, k.p, k.keys)
				cache[k] = moves
			}
			for _, m := range moves {
				next := s
				next.positions[r] = m.p
				next.keys |= m.key
				cost := d + m.steps
				old, ok := best[next]
				if !ok || cost < old {
					best[next] = cost
					heap.Push(q, node{cost, next})
				}
			}
		}
	}
	panic("unreachable keys")
}
func Checks() {
	if Answer("#########\n#b.A.@.a#\n#########", false) != 8 || Answer("#######\n#@.a.b#\n#######", false) != 4 || Answer("#######\n#a.#Cd#\n##...##\n##.@.##\n##...##\n#cB#Ab#\n#######", true) != 8 || Answer("###############\n#d.ABC.#.....a#\n######@#@######\n###############\n######@#@######\n#b.....#.....c#\n###############", true) != 24 {
		panic("key maze check failed")
	}
}
