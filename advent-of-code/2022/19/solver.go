package day19

import (
	"regexp"
	"strconv"
	"strings"
)

func Geodes(costs [4][3]int, minutes int) int {
	caps := [3]int{}
	for _, c := range costs {
		for i := 0; i < 3; i++ {
			caps[i] = max(caps[i], c[i])
		}
	}
	type state struct {
		time   int
		stock  [3]int
		robots [4]int
	}
	memo := map[state]int{}
	var search func(int, [3]int, [4]int) int
	search = func(time int, stock [3]int, robots [4]int) int {
		k := state{time, stock, robots}
		if v, ok := memo[k]; ok {
			return v
		}
		result := robots[3] * time
		for kind := 3; kind >= 0; kind-- {
			if kind < 3 && robots[kind] >= caps[kind] {
				continue
			}
			wait, possible := 0, true
			for i := 0; i < 3; i++ {
				missing := costs[kind][i] - stock[i]
				if missing > 0 {
					if robots[i] == 0 {
						possible = false
						break
					}
					wait = max(wait, (missing+robots[i]-1)/robots[i])
				}
			}
			left := time - wait - 1
			if !possible || left <= 0 {
				continue
			}
			bots := robots
			bots[kind]++
			if robots[3]*(wait+1)+bots[3]*left+left*(left-1)/2 <= result {
				continue
			}
			resources := [3]int{}
			for i := 0; i < 3; i++ {
				resources[i] = min(stock[i]+robots[i]*(wait+1)-costs[kind][i], max(0, caps[i]*left-bots[i]*(left-1)))
			}
			result = max(result, robots[3]*(wait+1)+search(left, resources, bots))
		}
		memo[k] = result
		return result
	}
	return search(minutes, [3]int{}, [4]int{1, 0, 0, 0})
}
func Solve(s string, p int) string {
	pattern := regexp.MustCompile(`\d+`)
	total := 0
	if p == 2 {
		total = 1
	}
	for index, l := range strings.Split(strings.TrimSpace(s), "\n") {
		if p == 2 && index == 3 {
			break
		}
		nums := pattern.FindAllString(l, -1)
		if len(nums) != 7 {
			panic("blueprint")
		}
		v := [7]int{}
		for i, n := range nums {
			a, e := strconv.Atoi(n)
			if e != nil {
				panic(e)
			}
			v[i] = a
		}
		costs := [4][3]int{{v[1], 0, 0}, {v[2], 0, 0}, {v[3], v[4], 0}, {v[5], 0, v[6]}}
		if p == 1 {
			total += v[0] * Geodes(costs, 24)
		} else {
			total *= Geodes(costs, 32)
		}
	}
	return strconv.Itoa(total)
}
