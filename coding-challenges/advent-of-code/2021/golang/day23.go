package aoc2021

import (
	"container/heap"
	"regexp"
	"strings"
)

type amphItem struct {
	cost  int
	state string
}
type amphQueue []amphItem

func (q amphQueue) Len() int           { return len(q) }
func (q amphQueue) Less(i, j int) bool { return q[i].cost < q[j].cost }
func (q amphQueue) Swap(i, j int)      { q[i], q[j] = q[j], q[i] }
func (q *amphQueue) Push(x any)        { *q = append(*q, x.(amphItem)) }
func (q *amphQueue) Pop() any          { a := *q; x := a[len(a)-1]; *q = a[:len(a)-1]; return x }

func Day23(source string, part int) string {
	input := lines(source)
	require((len(input) == 5 || len(input) == 7) && input[0] == "#############" && input[len(input)-1] == "#########", "invalid burrow outline")
	require(regexp.MustCompile(`^#[ABCD.]{11}#$`).MatchString(input[1]), "invalid burrow hallway")
	hall := input[1][1:12]
	rows := []string{}
	for i, line := range input[2 : len(input)-1] {
		pattern := `^#[ABCD.]#[ABCD.]#[ABCD.]#[ABCD.]#$`
		if i == 0 {
			pattern = `^###[ABCD.]#[ABCD.]#[ABCD.]#[ABCD.]###$`
		}
		require(regexp.MustCompile(pattern).MatchString(line), "invalid burrow room row")
		cells := []byte{}
		for j := range line {
			if strings.ContainsRune("ABCD.", rune(line[j])) {
				cells = append(cells, line[j])
			}
		}
		rows = append(rows, string(cells))
	}
	for _, door := range []int{2, 4, 6, 8} {
		require(hall[door] == '.', "hallway door occupied")
	}
	if part == 2 && len(rows) == 2 {
		rows = []string{rows[0], "DCBA", "DBAC", rows[1]}
	}
	depth := len(rows)
	state := []byte(hall)
	goal := strings.Repeat(".", 11)
	for room := 0; room < 4; room++ {
		occupied := false
		for d := 0; d < depth; d++ {
			value := rows[d][room]
			if value != '.' {
				occupied = true
			} else {
				require(!occupied, "floating room occupant")
			}
			state = append(state, value)
		}
		goal += strings.Repeat(string(byte('A'+room)), depth)
	}
	for _, kind := range "ABCD" {
		require(strings.Count(string(state), string(kind)) == depth, "incorrect amphipod counts")
	}
	doors := []int{2, 4, 6, 8}
	stops := []int{0, 1, 3, 5, 7, 9, 10}
	energy := []int{1, 10, 100, 1000}
	clear := func(state string, a, b int) bool {
		step := sign(b - a)
		for position := a + step; position != b+step; position += step {
			if state[position] != '.' {
				return false
			}
		}
		return true
	}
	destination := func(state string, room int, kind byte) int {
		result := -1
		for d := 0; d < depth; d++ {
			value := state[11+room*depth+d]
			if value != '.' && value != kind {
				return -1
			}
			if value == '.' {
				result = d
			}
		}
		return result
	}
	initial := string(state)
	costs := map[string]int{initial: 0}
	queue := &amphQueue{{0, initial}}
	heap.Init(queue)
	for queue.Len() > 0 {
		item := heap.Pop(queue).(amphItem)
		state, cost := item.state, item.cost
		if costs[state] != cost {
			continue
		}
		if state == goal {
			return answer(cost)
		}
		move := func(origin, target, distance, home int) {
			changed := []byte(state)
			changed[target], changed[origin] = state[origin], '.'
			following := string(changed)
			candidate := plus(cost, times(distance, energy[home]))
			previous, ok := costs[following]
			if !ok || candidate < previous {
				costs[following] = candidate
				heap.Push(queue, amphItem{candidate, following})
			}
		}
		for position := 0; position < 11; position++ {
			kind := state[position]
			if kind == '.' {
				continue
			}
			room := int(kind - 'A')
			target := destination(state, room, kind)
			if target >= 0 && clear(state, position, doors[room]) {
				move(position, 11+room*depth+target, abs(position-doors[room])+target+1, room)
			}
		}
		for room, door := range doors {
			top := -1
			for d := 0; d < depth; d++ {
				if state[11+room*depth+d] != '.' {
					top = d
					break
				}
			}
			if top < 0 {
				continue
			}
			origin := 11 + room*depth + top
			kind := state[origin]
			home := int(kind - 'A')
			settled := room == home
			for d := top; d < depth; d++ {
				settled = settled && state[11+room*depth+d] == kind
			}
			if settled {
				continue
			}
			if room != home {
				target := destination(state, home, kind)
				if target >= 0 && clear(state, door, doors[home]) {
					move(origin, 11+home*depth+target, top+target+2+abs(door-doors[home]), home)
				}
			}
			for _, position := range stops {
				if clear(state, door, position) {
					move(origin, position, top+1+abs(door-position), home)
				}
			}
		}
	}
	panic("burrow has no solution")
}
