package day22

import "strings"

func Infect(source string, bursts int, evolved bool) int {
	rows := strings.Split(strings.TrimRight(strings.ReplaceAll(source, "\r", ""), "\n"), "\n")
	n := len(rows)
	if n%2 == 0 {
		panic("Expected odd grid")
	}
	nodes := map[[2]int]byte{}
	for y, row := range rows {
		if len(row) != n {
			panic("Expected square grid")
		}
		for x, c := range []byte(row) {
			if c == '#' {
				nodes[[2]int{x - n/2, y - n/2}] = 2
			} else if c != '.' {
				panic("Invalid node")
			}
		}
	}
	x, y, direction, answer := 0, 0, 0, 0
	moves := [4][2]int{{0, -1}, {1, 0}, {0, 1}, {-1, 0}}
	for i := 0; i < bursts; i++ {
		key := [2]int{x, y}
		state := nodes[key]
		turn := -1
		if evolved {
			turn = int(state) - 1
		} else if state == 2 {
			turn = 1
		}
		direction = (direction + turn + 4) % 4
		increment := byte(2)
		if evolved {
			increment = 1
		}
		next := (state + increment) % 4
		if next == 0 {
			delete(nodes, key)
		} else {
			nodes[key] = next
		}
		if next == 2 {
			answer++
		}
		x += moves[direction][0]
		y += moves[direction][1]
	}
	return answer
}
