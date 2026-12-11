package solver

import (
	"sort"
	"strconv"
	"strings"
)

func Solve(text string, part int) string {
	graph := map[string]map[string]bool{}
	for _, line := range strings.Split(strings.TrimSpace(text), "\n") {
		edge := strings.Split(strings.TrimSpace(line), "-")
		if len(edge) != 2 || edge[0] == "" || edge[1] == "" || edge[0] == edge[1] {
			panic("Invalid edge")
		}
		a, b := edge[0], edge[1]
		if graph[a] == nil {
			graph[a] = map[string]bool{}
		}
		if graph[b] == nil {
			graph[b] = map[string]bool{}
		}
		graph[a][b] = true
		graph[b][a] = true
	}
	nodes := []string{}
	for v := range graph {
		nodes = append(nodes, v)
	}
	sort.Strings(nodes)
	if part == 1 {
		count := 0
		for i, a := range nodes {
			for j := i + 1; j < len(nodes); j++ {
				b := nodes[j]
				if !graph[a][b] {
					continue
				}
				for _, c := range nodes[j+1:] {
					if graph[a][c] && graph[b][c] && (strings.HasPrefix(a, "t") || strings.HasPrefix(b, "t") || strings.HasPrefix(c, "t")) {
						count++
					}
				}
			}
		}
		return strconv.Itoa(count)
	}
	best := []string{}
	var search func([]string, []string)
	search = func(clique, candidates []string) {
		if len(clique) > len(best) || (len(clique) == len(best) && strings.Join(clique, ",") < strings.Join(best, ",")) {
			best = append([]string{}, clique...)
		}
		for i, v := range candidates {
			if len(clique)+len(candidates)-i < len(best) {
				break
			}
			next := []string{}
			for _, w := range candidates[i+1:] {
				if graph[v][w] {
					next = append(next, w)
				}
			}
			search(append(clique, v), next)
		}
	}
	search(nil, nodes)
	return strings.Join(best, ",")
}
