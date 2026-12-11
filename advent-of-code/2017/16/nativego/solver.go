package day16

import (
	"strconv"
	"strings"
)

func number(s string) int {
	n, e := strconv.Atoi(s)
	if e != nil || n < 0 {
		panic("invalid number")
	}
	return n
}
func power(p []int, index, rounds int) int {
	length, node := 1, p[index]
	for node != index {
		length++
		node = p[node]
	}
	node = index
	for i := 0; i < rounds%length; i++ {
		node = p[node]
	}
	return node
}
func Dance(source string, size, rounds int) string {
	p, l := make([]int, size), make([]int, size)
	for i := range p {
		p[i] = i
		l[i] = i
	}
	for _, m := range strings.Split(strings.TrimSpace(source), ",") {
		if len(m) < 2 {
			panic("invalid dance move")
		}
		args := m[1:]
		switch m[0] {
		case 's':
			shift := number(args) % size
			copyP := append([]int(nil), p...)
			for i := range p {
				p[(i+shift)%size] = copyP[i]
			}
		case 'x':
			pair := strings.Split(args, "/")
			if len(pair) != 2 {
				panic("invalid exchange")
			}
			a, b := number(pair[0]), number(pair[1])
			if a >= size || b >= size {
				panic("invalid exchange")
			}
			p[a], p[b] = p[b], p[a]
		case 'p':
			pair := strings.Split(args, "/")
			if len(pair) != 2 || len(pair[0]) != 1 || len(pair[1]) != 1 {
				panic("invalid partner")
			}
			a, b := int(pair[0][0])-97, int(pair[1][0])-97
			if a < 0 || b < 0 || a >= size || b >= size {
				panic("invalid partner")
			}
			for i, n := range l {
				if n == a {
					l[i] = b
				} else if n == b {
					l[i] = a
				}
			}
		default:
			panic("invalid dance move")
		}
	}
	out := make([]byte, size)
	for i := range out {
		out[i] = byte(97 + power(l, power(p, i, rounds), rounds))
	}
	return string(out)
}
func Solve(source string, part int) string {
	rounds := 1
	if part == 2 {
		rounds = 1000000000
	}
	return Dance(source, 16, rounds)
}
