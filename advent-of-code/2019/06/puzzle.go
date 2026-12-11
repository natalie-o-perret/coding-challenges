package puzzle

import "strings"

func ancestors(tree map[string]string, node string) []string {
	var path []string
	seen := map[string]bool{node: true}
	for {
		parent, ok := tree[node]
		if !ok {
			return path
		}
		node = parent
		if seen[node] {
			panic("orbit cycle")
		}
		seen[node] = true
		path = append(path, node)
	}
}
func Solve(text string, part int) int64 {
	tree := map[string]string{}
	for _, line := range strings.Fields(text) {
		pair := strings.Split(line, ")")
		if len(pair) != 2 || pair[0] == "" || pair[1] == "" {
			panic("invalid orbit")
		}
		if _, ok := tree[pair[1]]; ok {
			panic("duplicate parent")
		}
		tree[pair[1]] = pair[0]
	}
	if part == 1 {
		var total int64
		for n := range tree {
			total += int64(len(ancestors(tree, n)))
		}
		return total
	}
	if tree["YOU"] == "" || tree["SAN"] == "" {
		panic("missing endpoints")
	}
	a := ancestors(tree, "YOU")
	b := ancestors(tree, "SAN")
	indices := map[string]int{}
	for i, n := range a {
		indices[n] = i
	}
	best := int64(1<<63 - 1)
	for j, n := range b {
		if i, ok := indices[n]; ok {
			best = min(best, int64(i+j))
		}
	}
	if best == 1<<63-1 {
		panic("disconnected orbits")
	}
	return best
}
func Check() bool {
	s := "COM)B B)C C)D D)E E)F B)G G)H D)I E)J J)K K)L"
	return Solve(s, 1) == 42 && Solve(s+" K)YOU I)SAN", 2) == 4
}
