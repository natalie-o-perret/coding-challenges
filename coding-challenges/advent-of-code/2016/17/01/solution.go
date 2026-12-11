package main

import (
	"fmt"
	aoc2016 "github.com/natalie-o-perret/coding-challenges/advent-of-code/2016/common"
	"os"
	"strings"
)

type state struct {
	x, y int
	path string
}

func solve(code string, longest bool) string {
	if code == "" || strings.ContainsAny(code, " \r\n\t") {
		panic("Invalid passcode")
	}
	queue := []state{{0, 0, ""}}
	best := -1
	moves := []state{{0, -1, "U"}, {0, 1, "D"}, {-1, 0, "L"}, {1, 0, "R"}}
	for head := 0; head < len(queue); head++ {
		s := queue[head]
		queue[head] = state{}
		if s.x == 3 && s.y == 3 {
			if !longest {
				return s.path
			}
			if len(s.path) > best {
				best = len(s.path)
			}
			continue
		}
		hash := aoc2016.Md5(code + s.path)
		for i, m := range moves {
			x, y := s.x+m.x, s.y+m.y
			if hash[i] >= 'b' && hash[i] <= 'f' && x >= 0 && x < 4 && y >= 0 && y < 4 {
				queue = append(queue, state{x, y, s.path + m.path})
			}
		}
	}
	if best < 0 {
		panic("No route to vault")
	}
	return fmt.Sprint(best)
}
func main() {
	if solve("ihgpwlah", false) != "DDRRRD" || solve("ihgpwlah", true) != "370" {
		panic("sample")
	}
	input, e := os.ReadFile("../input.txt")
	if e != nil {
		panic(e)
	}
	fmt.Println("Go: " + solve(strings.TrimSpace(string(input)), false))
}
