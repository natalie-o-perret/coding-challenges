package solver

import (
	"fmt"
	ic "github.com/natalie-o-perret/coding-challenges/advent-of-code/2019/intcode"
)

type point struct{ x, y int }

var directions = []point{{0, -1}, {0, 1}, {-1, 0}, {1, 0}}

func move(vm *ic.VM, command int64) (*ic.VM, int64) {
	vm = vm.Clone()
	vm.Inputs = append(vm.Inputs, command)
	ev := vm.Run()
	if ev.State != ic.Output || ev.Value < 0 || ev.Value > 2 {
		panic("Invalid droid response")
	}
	if vm.Run().State != ic.Blocked {
		panic("Droid did not wait for command")
	}
	return vm, ev.Value
}
func Explore(program []int64) (map[point]int64, point, int) {
	type state struct {
		p     point
		vm    *ic.VM
		steps int
	}
	tiles := map[point]int64{{0, 0}: 1}
	queue := []state{{point{}, ic.New(program), 0}}
	var oxygen point
	distance := -1
	for head := 0; head < len(queue); head++ {
		s := queue[head]
		for k, d := range directions {
			p := point{s.p.x + d.x, s.p.y + d.y}
			if _, ok := tiles[p]; ok {
				continue
			}
			next, status := move(s.vm, int64(k+1))
			tiles[p] = status
			if status != 0 {
				queue = append(queue, state{p, next, s.steps + 1})
			}
			if status == 2 {
				if distance >= 0 {
					panic("Multiple oxygen systems")
				}
				oxygen = p
				distance = s.steps + 1
			}
		}
	}
	if distance < 0 {
		panic("No oxygen system")
	}
	return tiles, oxygen, distance
}
func Fill(tiles map[point]int64, oxygen point) int {
	type state struct {
		p     point
		steps int
	}
	queue := []state{{oxygen, 0}}
	seen := map[point]bool{oxygen: true}
	longest := 0
	for head := 0; head < len(queue); head++ {
		s := queue[head]
		longest = max(longest, s.steps)
		for _, d := range directions {
			p := point{s.p.x + d.x, s.p.y + d.y}
			if tiles[p] != 0 && !seen[p] {
				seen[p] = true
				queue = append(queue, state{p, s.steps + 1})
			}
		}
	}
	return longest
}
func Solve(text string, part int) string {
	tiles, oxygen, distance := Explore(ic.Parse(text))
	if part == 1 {
		return fmt.Sprint(distance)
	}
	return fmt.Sprint(Fill(tiles, oxygen))
}
func SelfTest() {
	tiles, oxygen, distance := Explore([]int64{3, 200, 1008, 201, 0, 202, 1005, 202, 21, 1008, 200, 2, 202, 1005, 202, 42, 104, 0, 1105, 1, 0, 1008, 200, 1, 202, 1005, 202, 33, 104, 0, 1105, 1, 0, 1101, 1, 0, 201, 104, 2, 1105, 1, 0, 1101, 0, 0, 201, 104, 1, 1105, 1, 0})
	if distance != 1 || oxygen != (point{0, -1}) || len(tiles) != 8 || Fill(tiles, oxygen) != 1 {
		panic("Droid assertion failed")
	}
}
