package aoc2021

import (
	"math/big"
	"strings"
)

type caveState struct {
	node int
	mask string
	used bool
}

func Day12(source string, part int) string {
	names := []string{}
	ids := map[string]int{}
	edges := []map[int]bool{}
	id := func(name string) int {
		if value, ok := ids[name]; ok {
			return value
		}
		require(name != "" && (name == strings.ToLower(name) || name == strings.ToUpper(name)), "invalid cave name")
		for _, c := range name {
			require(c >= 'a' && c <= 'z' || c >= 'A' && c <= 'Z', "invalid cave name")
		}
		value := len(names)
		ids[name] = value
		names = append(names, name)
		edges = append(edges, map[int]bool{})
		return value
	}
	for _, line := range lines(source) {
		pair := strings.Split(line, "-")
		require(len(pair) == 2, "invalid cave edge")
		a, b := id(pair[0]), id(pair[1])
		edges[a][b] = true
		edges[b][a] = true
	}
	startID, ok := ids["start"]
	require(ok, "missing start")
	endID, ok := ids["end"]
	require(ok, "missing end")
	small := map[int]int{}
	for i, name := range names {
		if name == strings.ToLower(name) {
			small[i] = len(small)
		}
	}
	mask := []byte(strings.Repeat("0", len(small)))
	mask[small[startID]] = '1'
	start := caveState{startID, string(mask), part == 1}
	states := []caveState{start}
	indexes := map[caveState]int{start: 0}
	graph, reverse := [][]int{}, [][]int{{}}
	for cursor := 0; cursor < len(states); cursor++ {
		state := states[cursor]
		next := []int{}
		if state.node != endID {
			for node := range edges[state.node] {
				if node == startID {
					continue
				}
				following := caveState{node, state.mask, state.used}
				if bit, ok := small[node]; ok {
					if state.mask[bit] == '1' {
						if state.used {
							continue
						}
						following.used = true
					} else {
						bytes := []byte(state.mask)
						bytes[bit] = '1'
						following.mask = string(bytes)
					}
				}
				j, ok := indexes[following]
				if !ok {
					j = len(states)
					indexes[following] = j
					states = append(states, following)
					reverse = append(reverse, nil)
				}
				next = append(next, j)
				reverse[j] = append(reverse[j], cursor)
			}
		}
		graph = append(graph, next)
	}
	relevant := make([]bool, len(states))
	pending := []int{}
	for i, state := range states {
		if state.node == endID {
			relevant[i] = true
			pending = append(pending, i)
		}
	}
	for i := 0; i < len(pending); i++ {
		for _, previous := range reverse[pending[i]] {
			if !relevant[previous] {
				relevant[previous] = true
				pending = append(pending, previous)
			}
		}
	}
	if !relevant[0] {
		return "0"
	}
	indegree := make([]int, len(states))
	ready := []int{}
	counts := make([]big.Int, len(states))
	counts[0].SetInt64(1)
	for i := range states {
		if relevant[i] {
			for _, previous := range reverse[i] {
				if relevant[previous] {
					indegree[i]++
				}
			}
			if indegree[i] == 0 {
				ready = append(ready, i)
			}
		}
	}
	for i := 0; i < len(ready); i++ {
		node := ready[i]
		for _, following := range graph[node] {
			if relevant[following] {
				counts[following].Add(&counts[following], &counts[node])
				indegree[following]--
				if indegree[following] == 0 {
					ready = append(ready, following)
				}
			}
		}
	}
	require(len(ready) == len(pending), "infinitely many paths through big-cave cycles")
	total := new(big.Int)
	for i, state := range states {
		if state.node == endID {
			total.Add(total, &counts[i])
		}
	}
	return total.String()
}
