package main

import (
	"container/heap"
	"fmt"
	"os"
	"regexp"
	"strconv"
	"strings"
)

type cube struct {
	count          int
	distance, size int64
	corner         [3]int64
}
type queue []cube

func (q queue) Len() int { return len(q) }
func (q queue) Less(i, j int) bool {
	a, b := q[i], q[j]
	if a.count != b.count {
		return a.count > b.count
	}
	if a.distance != b.distance {
		return a.distance < b.distance
	}
	return a.size < b.size
}
func (q queue) Swap(i, j int) { q[i], q[j] = q[j], q[i] }
func (q *queue) Push(v any)   { *q = append(*q, v.(cube)) }
func (q *queue) Pop() any     { a := *q; v := a[len(a)-1]; *q = a[:len(a)-1]; return v }
func distance(p, c [3]int64, size int64) int64 {
	var d int64
	for k := 0; k < 3; k++ {
		if p[k] < c[k] {
			d += c[k] - p[k]
		} else if p[k] > c[k]+size-1 {
			d += p[k] - (c[k] + size - 1)
		}
	}
	return d
}
func solve(source string) int64 {
	re := regexp.MustCompile(`^pos=<(-?\d+),(-?\d+),(-?\d+)>, r=(\d+)$`)
	bots := [][4]int64{}
	// shortcut: bot values fit +/-10^15, use checked wider arithmetic for larger coordinates.
	for _, line := range strings.Split(source, "\n") {
		line = strings.TrimSpace(line)
		if line == "" {
			continue
		}
		m := re.FindStringSubmatch(line)
		if m == nil {
			panic("Invalid bot")
		}
		var b [4]int64
		for i := range b {
			v, e := strconv.ParseInt(m[i+1], 10, 64)
			if e != nil {
				panic(e)
			}
			if v < -1000000000000000 || v > 1000000000000000 {
				panic("Bot values must be within +/-10^15")
			}
			b[i] = v
		}
		bots = append(bots, b)
	}
	if len(bots) == 0 {
		panic("No bots")
	}
	var low, high [3]int64
	for k := 0; k < 3; k++ {
		low[k] = bots[0][k] - bots[0][3]
		high[k] = bots[0][k] + bots[0][3]
		for _, b := range bots {
			low[k] = min(low[k], b[k]-b[3])
			high[k] = max(high[k], b[k]+b[3])
		}
	}
	size := int64(1)
	for size <= max(high[0]-low[0], high[1]-low[1], high[2]-low[2]) {
		size *= 2
	}
	makeCube := func(c [3]int64, s int64) cube {
		n := 0
		for _, b := range bots {
			if distance([3]int64{b[0], b[1], b[2]}, c, s) <= b[3] {
				n++
			}
		}
		return cube{n, distance([3]int64{}, c, s), s, c}
	}
	q := &queue{makeCube(low, size)}
	heap.Init(q)
	for q.Len() > 0 {
		c := heap.Pop(q).(cube)
		if c.size == 1 {
			return c.distance
		}
		s := c.size / 2
		for _, x := range []int64{0, s} {
			for _, y := range []int64{0, s} {
				for _, z := range []int64{0, s} {
					heap.Push(q, makeCube([3]int64{c.corner[0] + x, c.corner[1] + y, c.corner[2] + z}, s))
				}
			}
		}
	}
	panic("No point")
}
func main() {
	if solve("pos=<-10,0,0>, r=0\npos=<-10,0,0>, r=0\npos=<1,0,0>, r=0") != 10 || solve("pos=<5,0,0>, r=0\npos=<2,0,0>, r=0") != 2 || solve("pos=<-5,-5,-5>, r=1\npos=<-4,-5,-5>, r=0") != 14 {
		panic("Bot test")
	}
	b, e := os.ReadFile("../input.txt")
	if e != nil {
		panic(e)
	}
	fmt.Printf("Go: %d\n", solve(string(b)))
}
