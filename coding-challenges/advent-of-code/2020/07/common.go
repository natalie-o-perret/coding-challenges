package day07

import (
	"regexp"
	"strconv"
	"strings"
)

type bag struct {
	colour string
	count  int64
}

func Solve(text string, part int) int64 {
	outer := regexp.MustCompile(`^([a-z]+ [a-z]+) bags contain (.+)\.$`)
	inner := regexp.MustCompile(`^([1-9][0-9]*) ([a-z]+ [a-z]+) bags?$`)
	rules := map[string][]bag{}
	for _, line := range strings.Split(strings.TrimSuffix(strings.ReplaceAll(text, "\r\n", "\n"), "\n"), "\n") {
		m := outer.FindStringSubmatch(line)
		if m == nil {
			panic("invalid rule")
		}
		if _, ok := rules[m[1]]; ok {
			panic("duplicate rule")
		}
		children := []bag{}
		if m[2] != "no other bags" {
			for _, item := range strings.Split(m[2], ", ") {
				c := inner.FindStringSubmatch(item)
				if c == nil {
					panic("invalid contained bag")
				}
				n, e := strconv.ParseInt(c[1], 10, 64)
				if e != nil {
					panic(e)
				}
				children = append(children, bag{c[2], n})
			}
		}
		rules[m[1]] = children
	}
	if _, ok := rules["shiny gold"]; !ok {
		panic("missing shiny gold rule")
	}
	memo := map[string]int64{}
	active := map[string]bool{}
	var visit func(string) int64
	visit = func(c string) int64 {
		if v, ok := memo[c]; ok {
			return v
		}
		if active[c] {
			panic("cyclic rules")
		}
		children, ok := rules[c]
		if !ok {
			panic("undefined colour")
		}
		active[c] = true
		var total int64
		for _, b := range children {
			v := visit(b.colour)
			if part == 1 {
				if b.colour == "shiny gold" || v != 0 {
					total = 1
				}
			} else {
				if v == 9223372036854775807 || b.count > 9223372036854775807/(v+1) {
					panic("bag count overflow")
				}
				n := b.count * (v + 1)
				if total > 9223372036854775807-n {
					panic("bag count overflow")
				}
				total += n
			}
		}
		active[c] = false
		memo[c] = total
		return total
	}
	for c := range rules {
		visit(c)
	}
	if part == 2 {
		return memo["shiny gold"]
	}
	var total int64
	for c, v := range memo {
		if c != "shiny gold" {
			total += v
		}
	}
	return total
}
