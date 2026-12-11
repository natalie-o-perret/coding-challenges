package solver

import "github.com/natalie-o-perret/coding-challenges/advent-of-code/2019/intcode"

func beam(program []int64, x, y int) bool {
	r := intcode.Execute(program, []int64{int64(x), int64(y)})
	if len(r) != 1 || r[0] < 0 || r[0] > 1 {
		panic("beam must return one boolean")
	}
	return r[0] == 1
}
func Square(probe func(int, int) bool, size int) int {
	if size <= 0 {
		panic("invalid square size")
	}
	var previous, older []int
	for diagonal := 0; ; diagonal++ {
		current := make([]int, diagonal+1)
		for x := 0; x <= diagonal; x++ {
			y := diagonal - x
			if probe(x, y) {
				left, up, corner := 0, 0, 0
				if x > 0 {
					left = previous[x-1]
				}
				if y > 0 {
					up = previous[x]
				}
				if x > 0 && y > 0 {
					corner = older[x-1]
				}
				current[x] = 1 + min(left, up, corner)
			}
			if current[x] >= size {
				return (x-size+1)*10000 + y - size + 1
			}
		}
		older, previous = previous, current
	}
}
func Answer(text string, part2 bool) int {
	p := intcode.Parse(text)
	if part2 {
		return Square(func(x, y int) bool { return beam(p, x, y) }, 100)
	}
	n := 0
	for y := 0; y < 50; y++ {
		for x := 0; x < 50; x++ {
			if beam(p, x, y) {
				n++
			}
		}
	}
	return n
}
func Checks() {
	intcode.SelfTest()
	if Square(func(x, y int) bool { return x >= y }, 3) != 20000 || Square(func(x, y int) bool { return x >= 2 && y >= 1 && (x != 3 || y != 2) }, 2) != 20003 || !beam(intcode.Parse("3,100,3,101,7,100,101,102,1008,102,0,102,4,102,99"), 4, 3) {
		panic("beam check failed")
	}
}
