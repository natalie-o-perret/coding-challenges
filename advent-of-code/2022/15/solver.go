package day15

import (
	"fmt"
	"sort"
	"strconv"
	"strings"
)

type sensor struct{ x, y, r, a, b int64 }

func abs(n int64) int64 {
	if n < 0 {
		return -n
	}
	return n
}
func parse(s string) []sensor {
	out := []sensor{}
	for _, l := range strings.Split(strings.TrimSpace(s), "\n") {
		var x, y, a, b int64
		if n, e := fmt.Sscanf(l, "Sensor at x=%d, y=%d: closest beacon is at x=%d, y=%d", &x, &y, &a, &b); e != nil || n != 4 {
			panic("sensor")
		}
		out = append(out, sensor{x, y, abs(x-a) + abs(y-b), a, b})
	}
	return out
}
func Coverage(s string, row int64) int64 {
	data := parse(s)
	intervals := [][2]int64{}
	beacons := map[int64]bool{}
	for _, v := range data {
		if v.b == row {
			beacons[v.a] = true
		}
		r := v.r - abs(v.y-row)
		if r >= 0 {
			intervals = append(intervals, [2]int64{v.x - r, v.x + r})
		}
	}
	sort.Slice(intervals, func(i, j int) bool { return intervals[i][0] < intervals[j][0] })
	merged := [][2]int64{}
	for _, v := range intervals {
		if len(merged) > 0 && v[0] <= merged[len(merged)-1][1]+1 {
			merged[len(merged)-1][1] = max(merged[len(merged)-1][1], v[1])
		} else {
			merged = append(merged, v)
		}
	}
	total := int64(0)
	for _, v := range merged {
		total += v[1] - v[0] + 1
		for x := range beacons {
			if x >= v[0] && x <= v[1] {
				total--
			}
		}
	}
	return total
}
func Distress(s string, bound int64) int64 {
	data := parse(s)
	stack := [][4]int64{{0, bound, 0, bound}}
	found := false
	answer := int64(0)
	for len(stack) > 0 {
		r := stack[len(stack)-1]
		stack = stack[:len(stack)-1]
		a, b, c, d := r[0], r[1], r[2], r[3]
		covered, intersects := false, false
		for _, v := range data {
			if max(abs(v.x-a), abs(v.x-b))+max(abs(v.y-c), abs(v.y-d)) <= v.r {
				covered = true
				break
			}
			if max(a-v.x, max(int64(0), v.x-b))+max(c-v.y, max(int64(0), v.y-d)) <= v.r {
				intersects = true
			}
		}
		if covered {
			continue
		}
		if !intersects || a == b && c == d {
			if a != b || c != d || found {
				panic("distress beacon not unique")
			}
			found = true
			answer = a*4000000 + c
		} else if b-a >= d-c {
			mid := (a + b) / 2
			stack = append(stack, [4]int64{a, mid, c, d}, [4]int64{mid + 1, b, c, d})
		} else {
			mid := (c + d) / 2
			stack = append(stack, [4]int64{a, b, c, mid}, [4]int64{a, b, mid + 1, d})
		}
	}
	if !found {
		panic("no distress beacon")
	}
	return answer
}
func Solve(s string, p int) string {
	if p == 1 {
		return strconv.FormatInt(Coverage(s, 2000000), 10)
	}
	return strconv.FormatInt(Distress(s, 4000000), 10)
}
