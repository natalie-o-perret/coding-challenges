package main

import (
	"fmt"
	"os"
	"sort"
	"strings"
)

type point struct{ x, y int }
type cart struct {
	p       point
	d, turn int
	alive   bool
}

func solve(source string, last bool) string {
	tracks := map[point]byte{}
	carts := []*cart{}
	for y, line := range strings.Split(strings.TrimRight(source, "\r\n"), "\n") {
		for x := 0; x < len(line); x++ {
			ch := line[x]
			if ch == '\r' {
				continue
			}
			if d := strings.IndexByte("^>v<", ch); d >= 0 {
				carts = append(carts, &cart{point{x, y}, d, 0, true})
				if d%2 == 0 {
					ch = '|'
				} else {
					ch = '-'
				}
			}
			if !strings.ContainsRune(" -|/\\+", rune(ch)) {
				panic("invalid track")
			}
			if ch != ' ' {
				tracks[point{x, y}] = ch
			}
		}
	}
	if len(carts) == 0 {
		panic("no carts")
	}
	seen := map[string]bool{}
	for {
		live := []*cart{}
		for _, c := range carts {
			if c.alive {
				live = append(live, c)
			}
		}
		sort.Slice(live, func(i, j int) bool { a, b := live[i].p, live[j].p; return a.y < b.y || a.y == b.y && a.x < b.x })
		if last && len(live) == 1 {
			return fmt.Sprintf("%d,%d", live[0].p.x, live[0].p.y)
		}
		if len(live) == 0 {
			panic("no surviving cart")
		}
		state := ""
		occupied := map[point]*cart{}
		for _, c := range live {
			state += fmt.Sprintf("%d,%d,%d,%d;", c.p.x, c.p.y, c.d, c.turn)
			occupied[c.p] = c
		}
		if seen[state] {
			panic("no terminating collision")
		}
		seen[state] = true
		for _, c := range live {
			if !c.alive {
				continue
			}
			delete(occupied, c.p)
			delta := [4]point{{0, -1}, {1, 0}, {0, 1}, {-1, 0}}[c.d]
			c.p.x += delta.x
			c.p.y += delta.y
			track, ok := tracks[c.p]
			if !ok {
				panic("cart left track")
			}
			if other, ok := occupied[c.p]; ok {
				c.alive = false
				other.alive = false
				delete(occupied, c.p)
				if !last {
					return fmt.Sprintf("%d,%d", c.p.x, c.p.y)
				}
				continue
			}
			switch track {
			case '/':
				c.d ^= 1
			case '\\':
				c.d = 3 - c.d
			case '+':
				c.d = (c.d + c.turn + 3) % 4
				c.turn = (c.turn + 1) % 3
			}
			occupied[c.p] = c
		}
	}
}

func main() {
	sample := "/>-<\\\n|   |\n| /<+-\\\n| | | v\n\\>+</ |\n  |   ^\n  \\<->/"
	if solve(sample, false) != "2,0" || solve(sample, true) != "6,4" || solve("><", false) != "1,0" || solve(">><", true) != "1,0" {
		panic("assertion failed")
	}
	data, err := os.ReadFile("../input.txt")
	if err != nil {
		panic(err)
	}
	fmt.Println("Go: " + solve(string(data), false))
}
