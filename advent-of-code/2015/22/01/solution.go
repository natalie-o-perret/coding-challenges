package main

import (
	"container/heap"
	"fmt"
	"os"
	"strconv"
	"strings"
)

type state [6]int
type node struct {
	spent int
	state state
}
type priority []node

func (q priority) Len() int           { return len(q) }
func (q priority) Less(i, j int) bool { return q[i].spent < q[j].spent }
func (q priority) Swap(i, j int)      { q[i], q[j] = q[j], q[i] }
func (q *priority) Push(v any)        { *q = append(*q, v.(node)) }
func (q *priority) Pop() any          { old := *q; v := old[len(old)-1]; *q = old[:len(old)-1]; return v }

func effects(s state) state {
	if s[4] > 0 {
		s[2] -= 3
	}
	if s[5] > 0 {
		s[1] += 101
	}
	for i := 3; i < 6; i++ {
		if s[i] > 0 {
			s[i]--
		}
	}
	return s
}

func leastMana(boss, damage int, hard bool, hp, mana int) int {
	q := &priority{{0, state{hp, mana, boss, 0, 0, 0}}}
	seen := map[state]int{}
	for q.Len() > 0 {
		n := heap.Pop(q).(node)
		if old, ok := seen[n.state]; ok && old <= n.spent {
			continue
		}
		seen[n.state] = n.spent
		if n.state[2] <= 0 {
			return n.spent
		}
		player := n.state
		if hard {
			player[0]--
		}
		if player[0] <= 0 {
			continue
		}
		s := effects(player)
		if s[2] <= 0 {
			return n.spent
		}
		for spell, cost := range []int{53, 73, 113, 173, 229} {
			if s[1] < cost || (spell == 2 && s[3] > 0) || (spell == 3 && s[4] > 0) || (spell == 4 && s[5] > 0) {
				continue
			}
			next := s
			next[1] -= cost
			switch spell {
			case 0:
				next[2] -= 4
			case 1:
				next[2] -= 2
				next[0] += 2
			case 2:
				next[3] = 6
			case 3:
				next[4] = 6
			case 4:
				next[5] = 5
			}
			if next[2] > 0 {
				next = effects(next)
				if next[2] > 0 {
					hit := damage
					if next[3] > 0 {
						hit -= 7
					}
					if hit < 1 {
						hit = 1
					}
					next[0] -= hit
				}
			}
			// Generated wins must compete with cheaper queued paths.
			if next[0] > 0 {
				heap.Push(q, node{n.spent + cost, next})
			}
		}
	}
	return -1
}

func solve(source string, hard bool) int {
	stats := map[string]int{}
	for _, line := range strings.Split(source, "\n") {
		if strings.TrimSpace(line) == "" {
			continue
		}
		key, value, ok := strings.Cut(line, ":")
		if !ok {
			panic("invalid boss stat")
		}
		n, err := strconv.Atoi(strings.TrimSpace(value))
		if err != nil {
			panic(err)
		}
		stats[strings.TrimSpace(key)] = n
	}
	hp, ok := stats["Hit Points"]
	damage, found := stats["Damage"]
	if !ok || !found || hp <= 0 || damage < 0 {
		panic("invalid boss stats")
	}
	return leastMana(hp, damage, hard, 50, 500)
}

func main() {
	if effects(state{10, 0, 9, 1, 1, 1}) != (state{10, 101, 6, 0, 0, 0}) || leastMana(13, 8, false, 10, 250) != 226 || leastMana(14, 8, false, 10, 250) != 641 || leastMana(4, 100, false, 1, 53) != 53 || leastMana(1, 8, true, 1, 500) != -1 || solve("Hit Points: 55\nDamage: 8\n", false) != 953 || solve("Hit Points: 55\nDamage: 8\n", true) != 1289 {
		panic("wizard tests failed")
	}
	input, err := os.ReadFile("../input.txt")
	if err != nil {
		panic(err)
	}
	fmt.Printf("Go: %d\n", solve(string(input), false))
}
