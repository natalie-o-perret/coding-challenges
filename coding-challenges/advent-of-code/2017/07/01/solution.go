package main

import (
	"fmt"
	"os"
	"strconv"
	"strings"
)

func checkedAdd(a, b int64) int64 {
	if (b > 0 && a > (1<<63-1)-b) || (b < 0 && a < (-1<<63)-b) {
		panic("integer overflow")
	}
	return a + b
}
func number(s string) int64 {
	n, err := strconv.ParseInt(s, 10, 64)
	if err != nil {
		panic(err)
	}
	return n
}

type node struct {
	weight   int64
	children []string
}

func solve(source string, part int) string {
	nodes := map[string]node{}
	parents := map[string]string{}
	for _, line := range strings.Split(strings.TrimSpace(source), "\n") {
		fields := strings.Fields(strings.NewReplacer("(", "", ")", "", ",", "").Replace(line))
		if len(fields) < 2 || (len(fields) > 2 && fields[2] != "->") {
			panic("invalid node")
		}
		name := fields[0]
		if _, ok := nodes[name]; ok {
			panic("duplicate node")
		}
		children := []string{}
		if len(fields) > 2 {
			children = fields[3:]
		}
		nodes[name] = node{number(fields[1]), children}
	}
	for name, n := range nodes {
		for _, c := range n.children {
			if _, ok := nodes[c]; !ok {
				panic("missing node")
			}
			if _, ok := parents[c]; ok {
				panic("multiple parents")
			}
			parents[c] = name
		}
	}
	root := ""
	for name := range nodes {
		if _, ok := parents[name]; !ok {
			if root != "" {
				panic("multiple roots")
			}
			root = name
		}
	}
	if root == "" {
		panic("no root")
	}
	totals := map[string]int64{}
	visiting := map[string]bool{}
	var total func(string) int64
	total = func(name string) int64 {
		if visiting[name] {
			panic("cycle")
		}
		visiting[name] = true
		sum := nodes[name].weight
		for _, c := range nodes[name].children {
			sum = checkedAdd(sum, total(c))
		}
		visiting[name] = false
		totals[name] = sum
		return sum
	}
	total(root)
	if len(totals) != len(nodes) {
		panic("disconnected tower")
	}
	if part == 1 {
		return root
	}
	var check func(string, string, int64) (int64, bool)
	check = func(name, changed string, delta int64) (int64, bool) {
		n := nodes[name]
		sum := n.weight
		if name == changed {
			sum = checkedAdd(sum, delta)
		}
		var first int64
		for i, c := range n.children {
			v, ok := check(c, changed, delta)
			if !ok || (i > 0 && v != first) {
				return 0, false
			}
			first = v
			sum = checkedAdd(sum, v)
		}
		return sum, true
	}
	answers := []int64{}
	for name, n := range nodes {
		branch := name
		for {
			parent, ok := parents[branch]
			if !ok {
				break
			}
			found := false
			for _, sibling := range nodes[parent].children {
				if sibling != branch {
					delta := totals[sibling] - totals[branch]
					if _, balanced := check(root, name, delta); delta != 0 && balanced {
						answers = append(answers, checkedAdd(n.weight, delta))
					}
					found = true
					break
				}
			}
			if found {
				break
			}
			branch = parent
		}
	}
	if len(answers) != 1 {
		panic("ambiguous or balanced tower")
	}
	return strconv.FormatInt(answers[0], 10)
}
func main() {
	if solve("root (1) -> left, right\nleft (1) -> a, b, c\na (2)\nb (2)\nc (3)\nright (7)", 1) != "root" {
		panic("edge case failed")
	}
	if solve("pbga (66)\nxhth (57)\nebii (61)\nhavc (66)\nktlj (57)\nfwft (72) -> ktlj, cntj, xhth\nqoyq (66)\npadx (45) -> pbga, havc, qoyq\ntknk (41) -> ugml, padx, fwft\njptl (61)\nugml (68) -> gyxo, ebii, jptl\ngyxo (61)\ncntj (57)", 1) != "tknk" {
		panic("sample failed")
	}
	data, err := os.ReadFile("../input.txt")
	if err != nil {
		panic(err)
	}
	fmt.Println("Go:", solve(string(data), 1))
}
