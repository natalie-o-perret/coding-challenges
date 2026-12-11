package day16

import (
	"regexp"
	"strconv"
	"strings"
)

func Solve(s string, p int) string {
	graph := map[string][]string{}
	rates := map[string]int{}
	pattern := regexp.MustCompile(`^Valve ([A-Z]+) has flow rate=(\d+); tunnels? leads? to valves? (.+)$`)
	valves := []string{}
	for _, l := range strings.Split(strings.TrimSpace(s), "\n") {
		m := pattern.FindStringSubmatch(l)
		if m == nil {
			panic("valve")
		}
		rate, e := strconv.Atoi(m[2])
		if e != nil {
			panic(e)
		}
		rates[m[1]] = rate
		graph[m[1]] = strings.Split(m[3], ", ")
		if rate > 0 {
			valves = append(valves, m[1])
		}
	}
	valves = append(valves, "AA")
	n := len(valves) - 1
	if n > 24 {
		panic("too many useful valves for subset DP")
	}
	dist := make([][]int, n+1)
	for i, start := range valves {
		d := map[string]int{start: 0}
		q := []string{start}
		for len(q) > 0 {
			v := q[0]
			q = q[1:]
			ns, ok := graph[v]
			if !ok {
				panic("unknown valve")
			}
			for _, u := range ns {
				if _, ok := d[u]; !ok {
					d[u] = d[v] + 1
					q = append(q, u)
				}
			}
		}
		dist[i] = make([]int, n)
		for j := 0; j < n; j++ {
			v, ok := d[valves[j]]
			if !ok {
				v = 1000000
			}
			dist[i][j] = v
		}
	}
	memo := map[[3]int]int{}
	var best func(int, int, int) int
	best = func(node, time, mask int) int {
		k := [3]int{node, time, mask}
		if v, ok := memo[k]; ok {
			return v
		}
		result := 0
		for i := 0; i < n; i++ {
			left := time - dist[node][i] - 1
			if mask&(1<<i) != 0 && left > 0 {
				result = max(result, rates[valves[i]]*left+best(i, left, mask^(1<<i)))
			}
		}
		memo[k] = result
		return result
	}
	mask := (1 << n) - 1
	if p == 1 {
		return strconv.Itoa(best(n, 30, mask))
	}
	result := 0
	for subset := 0; subset <= mask; subset++ {
		result = max(result, best(n, 26, subset)+best(n, 26, mask^subset))
	}
	return strconv.Itoa(result)
}
