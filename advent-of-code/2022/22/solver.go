package day22

import (
	"math"
	"regexp"
	"strconv"
	"strings"
)

type vector [3]int
type orientation [3]vector

func neg(v vector) vector { return vector{-v[0], -v[1], -v[2]} }
func fold(o orientation, d int) orientation {
	u, v, n := o[0], o[1], o[2]
	return []orientation{{neg(n), v, u}, {u, neg(n), v}, {n, v, neg(u)}, {u, n, neg(v)}}[d]
}
func Solve(s string, p int) string {
	blocks := strings.SplitN(strings.TrimRight(s, "\r\n"), "\n\n", 2)
	if len(blocks) != 2 {
		panic("map")
	}
	board := map[[2]int]byte{}
	x, y := int(^uint(0)>>1), 0
	for b, row := range strings.Split(blocks[0], "\n") {
		for a, c := range []byte(row) {
			if c == ' ' {
				continue
			}
			if c != '.' && c != '#' {
				panic("tile")
			}
			board[[2]int{a, b}] = c
			if b == 0 && c == '.' {
				x = min(x, a)
			}
		}
	}
	offset := x
	for pos := range board {
		offset = min(offset, pos[0])
	}
	normalised := map[[2]int]byte{}
	for pos, tile := range board {
		normalised[[2]int{pos[0] - offset, pos[1]}] = tile
	}
	board = normalised
	x -= offset
	dirs := [][2]int{{1, 0}, {0, 1}, {-1, 0}, {0, -1}}
	side := 0
	orientations := map[[2]int]orientation{}
	normals := map[vector][2]int{}
	if p == 2 {
		side = int(math.Sqrt(float64(len(board) / 6)))
		if side == 0 || side*side*6 != len(board) {
			panic("cube area")
		}
		faces := map[[2]int]bool{}
		for v := range board {
			faces[[2]int{v[0] / side, v[1] / side}] = true
		}
		start := [2]int{x / side, y / side}
		orientations[start] = orientation{{1, 0, 0}, {0, 1, 0}, {0, 0, 1}}
		q := [][2]int{start}
		for len(q) > 0 {
			v := q[0]
			q = q[1:]
			for d, step := range dirs {
				n := [2]int{v[0] + step[0], v[1] + step[1]}
				if faces[n] {
					expected := fold(orientations[v], d)
					if old, ok := orientations[n]; ok {
						if old != expected {
							panic("invalid net")
						}
					} else {
						orientations[n] = expected
						q = append(q, n)
					}
				}
			}
		}
		for f, o := range orientations {
			normals[o[2]] = f
		}
		if len(faces) != 6 || len(normals) != 6 {
			panic("invalid cube")
		}
	}
	tokens := regexp.MustCompile(`\d+|[LR]`).FindAllString(blocks[1], -1)
	if strings.Join(tokens, "") != blocks[1] {
		panic("route")
	}
	direction := 0
	for _, token := range tokens {
		if token == "R" {
			direction = (direction + 1) % 4
			continue
		}
		if token == "L" {
			direction = (direction + 3) % 4
			continue
		}
		count, e := strconv.Atoi(token)
		if e != nil {
			panic(e)
		}
		for i := 0; i < count; i++ {
			dx, dy := dirs[direction][0], dirs[direction][1]
			a, b, facing := x+dx, y+dy, direction
			if _, ok := board[[2]int{a, b}]; !ok {
				if p == 1 {
					a, b = x, y
					for pos := range board {
						if dx != 0 && pos[1] == y {
							if dx > 0 {
								a = min(a, pos[0])
							} else {
								a = max(a, pos[0])
							}
						}
						if dy != 0 && pos[0] == x {
							if dy > 0 {
								b = min(b, pos[1])
							} else {
								b = max(b, pos[1])
							}
						}
					}
				} else {
					face := [2]int{x / side, y / side}
					o := orientations[face]
					u, v, n := o[0], o[1], o[2]
					target, ok := normals[[]vector{u, v, neg(u), neg(v)}[direction]]
					if !ok {
						panic("cube target")
					}
					to := orientations[target]
					vectors := []vector{to[0], to[1], neg(to[0]), neg(to[1])}
					facing = -1
					for d, v := range vectors {
						if v == neg(n) {
							facing = d
						}
					}
					if facing < 0 {
						panic("facing")
					}
					offset, axis := x%side, u
					if direction%2 == 0 {
						offset, axis = y%side, v
					}
					targetAxis := to[0]
					if facing%2 == 0 {
						targetAxis = to[1]
					}
					if axis != targetAxis {
						if axis != neg(targetAxis) {
							panic("axis")
						}
						offset = side - 1 - offset
					}
					local := [][2]int{{0, offset}, {offset, 0}, {side - 1, offset}, {offset, side - 1}}[facing]
					a, b = target[0]*side+local[0], target[1]*side+local[1]
				}
			}
			tile, ok := board[[2]int{a, b}]
			if !ok {
				panic("missing cube tile")
			}
			if tile == '#' {
				break
			}
			x, y, direction = a, b, facing
		}
	}
	return strconv.Itoa(1000*(y+1) + 4*(x+offset+1) + direction)
}
