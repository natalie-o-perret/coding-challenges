package solver

import (
	"fmt"
	ic "github.com/natalie-o-perret/coding-challenges/advent-of-code/2019/intcode"
	"strings"
)

type point struct{ x, y int }

func Paint(program []int64, initial int64) (map[point]int64, map[point]bool) {
	vm := ic.New(program)
	panels := map[point]int64{{0, 0}: initial}
	painted := map[point]bool{}
	p := point{}
	d := 0
	pending := []int64{}
	directions := []point{{0, -1}, {1, 0}, {0, 1}, {-1, 0}}
	for {
		ev := vm.Run()
		switch ev.State {
		case ic.Halted:
			if len(pending) != 0 {
				panic("Incomplete paint pair")
			}
			return panels, painted
		case ic.Blocked:
			if len(pending) != 0 {
				panic("Input during paint pair")
			}
			vm.Inputs = append(vm.Inputs, panels[p])
		case ic.Output:
			if ev.Value != 0 && ev.Value != 1 {
				panic("Invalid paint or turn")
			}
			pending = append(pending, ev.Value)
			if len(pending) == 2 {
				panels[p] = pending[0]
				painted[p] = true
				if pending[1] == 1 {
					d = (d + 1) % 4
				} else {
					d = (d + 3) % 4
				}
				p = point{p.x + directions[d].x, p.y + directions[d].y}
				pending = nil
			}
		}
	}
}
func Render(panels map[point]int64) string {
	first := true
	var xmin, xmax, ymin, ymax int
	for p, c := range panels {
		if c == 1 {
			if first {
				xmin = p.x
				xmax = p.x
				ymin = p.y
				ymax = p.y
				first = false
			}
			xmin = min(xmin, p.x)
			xmax = max(xmax, p.x)
			ymin = min(ymin, p.y)
			ymax = max(ymax, p.y)
		}
	}
	if first {
		return ""
	}
	var rows []string
	for y := ymin; y <= ymax; y++ {
		var row strings.Builder
		for x := xmin; x <= xmax; x++ {
			if panels[point{x, y}] == 1 {
				row.WriteByte('#')
			} else {
				row.WriteByte(' ')
			}
		}
		rows = append(rows, strings.TrimRight(row.String(), " "))
	}
	return strings.Join(rows, "\n")
}
func Solve(text string, part int) string {
	initial := int64(0)
	if part == 2 {
		initial = 1
	}
	panels, painted := Paint(ic.Parse(text), initial)
	if part == 1 {
		return fmt.Sprint(len(painted))
	}
	return Render(panels)
}
func SelfTest() {
	panels, painted := Paint([]int64{3, 100, 104, 1, 104, 1, 3, 100, 104, 1, 104, 0, 99}, 0)
	black, _ := Paint([]int64{104, 0, 104, 0, 99}, 1)
	_, empty := Paint([]int64{99}, 1)
	if len(painted) != 2 || Render(panels) != "##" || Render(black) != "" || len(empty) != 0 {
		panic("Paint assertion failed")
	}
}
