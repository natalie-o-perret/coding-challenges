package solver

import (
	"math"
	"strings"
)

type maze struct {
	grid             []byte
	width            int
	positions, mates []int
	inner            []bool
}
type entry struct {
	p     int
	outer bool
}

func neighbours(p, w, length int) []int {
	x, y := p%w, p/w
	var out []int
	for _, q := range [][2]int{{x - 1, y}, {x + 1, y}, {x, y - 1}, {x, y + 1}} {
		if q[0] >= 0 && q[0] < w && q[1] >= 0 && q[1] < length/w {
			out = append(out, q[1]*w+q[0])
		}
	}
	return out
}
func upper(c byte) bool { return c >= 'A' && c <= 'Z' }
func parse(text string) maze {
	rows := strings.Split(strings.ReplaceAll(strings.TrimRight(text, "\r\n"), "\r", ""), "\n")
	w := 0
	for _, r := range rows {
		w = max(w, len(r))
		for _, c := range []byte(r) {
			if c != ' ' && c != '#' && c != '.' && !upper(c) {
				panic("invalid portal maze")
			}
		}
	}
	w += 2
	h := len(rows) + 2
	grid := []byte(strings.Repeat(" ", w*h))
	for y, r := range rows {
		copy(grid[(y+1)*w+1:], r)
	}
	exterior := map[int]bool{0: true}
	q := []int{0}
	for head := 0; head < len(q); head++ {
		for _, p := range neighbours(q[head], w, len(grid)) {
			if grid[p] == ' ' && !exterior[p] {
				exterior[p] = true
				q = append(q, p)
			}
		}
	}
	groups := map[string][]entry{}
	used := map[int]bool{}
	for p, c := range grid {
		if c != '.' {
			continue
		}
		x, y := p%w, p/w
		for _, d := range [][2]int{{1, 0}, {-1, 0}, {0, 1}, {0, -1}} {
			dx, dy := d[0], d[1]
			ax, ay, bx, by := x+dx, y+dy, x+2*dx, y+2*dy
			if ax < 0 || ax >= w || bx < 0 || bx >= w || ay < 0 || ay >= h || by < 0 || by >= h {
				continue
			}
			a, b := ay*w+ax, by*w+bx
			if !upper(grid[a]) || !upper(grid[b]) {
				continue
			}
			label := string([]byte{grid[a], grid[b]})
			if dx+dy < 0 {
				label = string([]byte{grid[b], grid[a]})
			}
			nx, ny := x+3*dx, y+3*dy
			outer := nx < 0 || nx >= w || ny < 0 || ny >= h || exterior[ny*w+nx]
			groups[label] = append(groups[label], entry{p, outer})
			used[a], used[b] = true, true
		}
	}
	for i, c := range grid {
		if upper(c) && !used[i] {
			panic("unattached portal label")
		}
	}
	for _, label := range []string{"AA", "ZZ"} {
		es := groups[label]
		if len(es) != 1 || !es[0].outer {
			panic("invalid terminal portal")
		}
	}
	positions, mates, inner := []int{groups["AA"][0].p, groups["ZZ"][0].p}, []int{0, 1}, []bool{false, false}
	for label, es := range groups {
		if label == "AA" || label == "ZZ" {
			continue
		}
		if len(es) != 2 || es[0].outer == es[1].outer {
			panic("portal needs inner and outer entrances")
		}
		i := len(positions)
		for _, e := range es {
			positions = append(positions, e.p)
			inner = append(inner, !e.outer)
		}
		mates = append(mates, i+1, i)
	}
	seen := map[int]bool{}
	for _, p := range positions {
		if seen[p] {
			panic("overlapping entrances")
		}
		seen[p] = true
	}
	return maze{grid, w, positions, mates, inner}
}
func matrix(n int) [][]int {
	d := make([][]int, n)
	for i := range d {
		d[i] = make([]int, n)
		for j := range d[i] {
			if i != j {
				d[i][j] = -1
			}
		}
	}
	return d
}
func corridors(m maze, positive bool) [][]int {
	n := len(m.positions)
	result := matrix(n)
	for i, start := range m.positions {
		if positive && i < 2 {
			continue
		}
		dist := make([]int, len(m.grid))
		for p := range dist {
			dist[p] = -1
		}
		dist[start] = 0
		q := []int{start}
		for head := 0; head < len(q); head++ {
			p := q[head]
			if p != start {
				endpoint := false
				for _, portal := range m.positions {
					if p == portal {
						endpoint = true
						break
					}
				}
				if endpoint {
					continue
				}
			}
			for _, next := range neighbours(p, m.width, len(m.grid)) {
				if m.grid[next] == '.' && dist[next] < 0 && !(positive && (next == m.positions[0] || next == m.positions[1])) {
					dist[next] = dist[p] + 1
					q = append(q, next)
				}
			}
		}
		for j, p := range m.positions {
			result[i][j] = dist[p]
		}
	}
	return result
}
func improve(d [][]int, i, j, v int) bool {
	if v >= 0 && (d[i][j] < 0 || v < d[i][j]) {
		d[i][j] = v
		return true
	}
	return false
}
func add(a, b int) int {
	if a > math.MaxInt-b {
		panic("portal distance overflow")
	}
	return a + b
}
func close(d [][]int) {
	n := len(d)
	for k := 0; k < n; k++ {
		for i := 0; i < n; i++ {
			for j := 0; j < n; j++ {
				if d[i][k] >= 0 && d[k][j] >= 0 {
					improve(d, i, j, add(d[i][k], d[k][j]))
				}
			}
		}
	}
}
func recursive(root, positive [][]int, mates []int, inner []bool) int {
	for i := 2; i < len(mates); i++ {
		if !inner[i] {
			for j := range mates {
				if i != j {
					root[i][j] = -1
					root[j][i] = -1
				}
			}
		}
	}
	for {
		close(positive)
		changed := false
		for i := 2; i < len(mates); i++ {
			if inner[i] {
				for j := 2; j < len(mates); j++ {
					d := positive[mates[i]][j]
					if !inner[j] && d >= 0 {
						changed = improve(positive, i, mates[j], add(d, 2)) || changed
					}
				}
			}
		}
		if !changed {
			break
		}
	}
	for i := 2; i < len(mates); i++ {
		if !inner[i] {
			continue
		}
		for j := 2; j < len(mates); j++ {
			d := positive[mates[i]][j]
			if !inner[j] && d >= 0 {
				improve(root, i, mates[j], add(d, 2))
			}
		}
	}
	close(root)
	return root[0][1]
}
func Answer(text string, part2 bool) int {
	m := parse(text)
	root := corridors(m, false)
	if part2 {
		return recursive(root, corridors(m, true), m.mates, m.inner)
	}
	for i := 2; i < len(m.mates); i++ {
		improve(root, i, m.mates[i], 1)
	}
	close(root)
	return root[0][1]
}

const sample = "         A\n         A\n  #######.#########\n  #######.........#\n  #######.#######.#\n  #######.#######.#\n  #######.#######.#\n  #####  B    ###.#\nBC...##  C    ###.#\n  ##.##       ###.#\n  ##...DE  F  ###.#\n  #####    G  ###.#\n  #########.#####.#\nDE..#######...###.#\n  #.#########.###.#\nFG..#########.....#\n  ###########.#####\n             Z\n             Z"

func Checks() {
	if Answer(sample, false) != 23 || Answer(sample, true) != 26 {
		panic("portal sample failed")
	}
	root := matrix(10)
	for _, p := range [][2]int{{0, 2}, {3, 4}, {5, 7}, {6, 9}, {8, 1}} {
		root[p[0]][p[1]] = 1
		root[p[1]][p[0]] = 1
	}
	positive := matrix(10)
	for i, row := range root {
		for j, d := range row {
			if i == j || i >= 2 && j >= 2 {
				positive[i][j] = d
			}
		}
	}
	if recursive(root, positive, []int{0, 1, 3, 2, 5, 4, 7, 6, 9, 8}, []bool{false, false, true, false, true, false, true, false, true, false}) != 9 {
		panic("nested portal check failed")
	}
	blocked := matrix(4)
	blocked[0][2] = 1
	blocked[2][1] = 1
	if recursive(blocked, matrix(4), []int{0, 1, 3, 2}, []bool{false, false, false, true}) != -1 {
		panic("outer portal wall check failed")
	}
}
