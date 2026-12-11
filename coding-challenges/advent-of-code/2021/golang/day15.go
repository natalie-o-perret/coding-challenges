package aoc2021

import (
	"container/heap"
	"math"
)

type riskItem struct{ cost, index int }
type riskQueue []riskItem

func (q riskQueue) Len() int           { return len(q) }
func (q riskQueue) Less(i, j int) bool { return q[i].cost < q[j].cost }
func (q riskQueue) Swap(i, j int)      { q[i], q[j] = q[j], q[i] }
func (q *riskQueue) Push(x any)        { *q = append(*q, x.(riskItem)) }
func (q *riskQueue) Pop() any          { a := *q; x := a[len(a)-1]; *q = a[:len(a)-1]; return x }

func Day15(source string, part int) string {
	rows := grid(source, "123456789")
	originalH, originalW := len(rows), len(rows[0])
	factor := 1
	if part == 2 {
		factor = 5
	}
	width, height := originalW*factor, originalH*factor
	distances := make([]int, width*height)
	for i := range distances {
		distances[i] = math.MaxInt
	}
	distances[0] = 0
	queue := &riskQueue{{0, 0}}
	heap.Init(queue)
	for queue.Len() > 0 {
		item := heap.Pop(queue).(riskItem)
		if item.cost != distances[item.index] {
			continue
		}
		if item.index == width*height-1 {
			return answer(item.cost)
		}
		p := point{item.index % width, item.index / width}
		for _, q := range neighbours(p, width, height) {
			risk := (int(rows[q.y%originalH][q.x%originalW]-'0')+q.x/originalW+q.y/originalH-1)%9 + 1
			index := q.y*width + q.x
			cost := plus(item.cost, risk)
			if cost < distances[index] {
				distances[index] = cost
				heap.Push(queue, riskItem{cost, index})
			}
		}
	}
	panic("unreachable exit")
}
