package main

import (
	"fmt"
	"os"
	"strconv"
	"strings"
)

func shortestRoute(source string) (int, error) {
	edges := map[string]map[string]int{}
	for _, line := range strings.Split(strings.TrimSpace(source), "\n") {
		fields := strings.Fields(line)
		if len(fields) != 5 || fields[1] != "to" || fields[3] != "=" {
			return 0, fmt.Errorf("invalid route")
		}
		distance, err := strconv.Atoi(fields[4])
		if err != nil || distance < 0 {
			return 0, fmt.Errorf("invalid distance")
		}
		for _, city := range []string{fields[0], fields[2]} {
			if edges[city] == nil {
				edges[city] = map[string]int{}
			}
		}
		edges[fields[0]][fields[2]], edges[fields[2]][fields[0]] = distance, distance
	}
	visited := map[string]bool{}
	var walk func(string) (int, bool)
	walk = func(current string) (int, bool) {
		if len(visited) == len(edges) {
			return 0, true
		}
		best, found := 0, false
		for next, distance := range edges[current] {
			if visited[next] {
				continue
			}
			visited[next] = true
			rest, ok := walk(next)
			delete(visited, next)
			if ok && (!found || distance+rest < best) {
				best, found = distance+rest, true
			}
		}
		return best, found
	}
	best, found := 0, false
	for start := range edges {
		visited[start] = true
		distance, ok := walk(start)
		delete(visited, start)
		if ok && (!found || distance < best) {
			best, found = distance, true
		}
	}
	if !found {
		return 0, fmt.Errorf("no full route")
	}
	return best, nil
}

func main() {
	for source, expected := range map[string]int{
		"London to Dublin = 464\nLondon to Belfast = 518\nDublin to Belfast = 141": 605,
		"A to B = 1\nA to C = 1\nB to C = 9":                                       2,
		"A to B = 0\nB to C = 5":                                                   5,
		"A to B = 0":                                                               0,
	} {
		actual, err := shortestRoute(source)
		if err != nil || actual != expected {
			panic("route assertion failed")
		}
	}
	for _, invalid := range []string{"", "A to B = 1\nC to D = 2", "A to B = -1", "A B 1"} {
		if _, err := shortestRoute(invalid); err == nil {
			panic("accepted invalid graph")
		}
	}
	input, err := os.ReadFile("../input.txt")
	if err != nil {
		panic(err)
	}
	answer, err := shortestRoute(string(input))
	if err != nil {
		panic(err)
	}
	fmt.Printf("Go: %d\n", answer)
}
