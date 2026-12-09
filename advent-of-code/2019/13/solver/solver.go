package solver

import (
	"fmt"
	ic "github.com/natalie-o-perret/coding-challenges/advent-of-code/2019/intcode"
)

func Play(program []int64, free bool) (int, int64) {
	vm := ic.New(program)
	if free {
		vm.Memory[0] = 2
	}
	tiles := map[[2]int64]int64{}
	var pending []int64
	var score, ball, paddle int64
	for {
		ev := vm.Run()
		switch ev.State {
		case ic.Halted:
			if len(pending) != 0 {
				panic("Incomplete tile")
			}
			blocks := 0
			for _, tile := range tiles {
				if tile == 2 {
					blocks++
				}
			}
			return blocks, score
		case ic.Blocked:
			if !free || len(pending) != 0 {
				panic("Unexpected joystick input")
			}
			var d int64
			if ball > paddle {
				d = 1
			} else if ball < paddle {
				d = -1
			}
			vm.Inputs = append(vm.Inputs, d)
		case ic.Output:
			pending = append(pending, ev.Value)
			if len(pending) == 3 {
				x, y, tile := pending[0], pending[1], pending[2]
				if x == -1 && y == 0 {
					score = tile
				} else {
					if x < 0 || y < 0 || tile < 0 || tile > 4 {
						panic("Invalid tile")
					}
					tiles[[2]int64{x, y}] = tile
					if tile == 3 {
						paddle = x
					}
					if tile == 4 {
						ball = x
					}
				}
				pending = nil
			}
		}
	}
}
func Solve(text string, part int) string {
	blocks, score := Play(ic.Parse(text), part == 2)
	if part == 1 {
		return fmt.Sprint(blocks)
	}
	return fmt.Sprint(score)
}
func SelfTest() {
	a, b := Play([]int64{104, 0, 104, 0, 104, 2, 104, 0, 104, 0, 104, 0, 99}, false)
	c, d := Play([]int64{2, 50, 51, 52, 104, 2, 104, 0, 104, 4, 3, 53, 104, -1, 104, 0, 4, 53, 99}, true)
	if a != 0 || b != 0 || c != 0 || d != 1 {
		panic("Arcade assertion failed")
	}
}
