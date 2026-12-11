package solver

import (
	"strconv"
	"strings"
)

func cups(source string, total, moves int) []int {
	text := strings.TrimSpace(source)
	labels := []int{}
	seen := map[int]bool{}
	for _, c := range text {
		if c < '1' || c > '9' || seen[int(c-'0')] {
			panic("Invalid cup labels")
		}
		n := int(c - '0')
		seen[n] = true
		labels = append(labels, n)
	}
	if len(labels) < 4 || total < len(labels) || moves < 0 {
		panic("Invalid cup parameters")
	}
	for i := 1; i <= len(labels); i++ {
		if !seen[i] {
			panic("Labels must permute 1 through cup count")
		}
	}
	links := make([]int, total+1)
	previous := labels[0]
	for _, label := range labels[1:] {
		links[previous] = label
		previous = label
	}
	for label := len(labels) + 1; label <= total; label++ {
		links[previous] = label
		previous = label
	}
	links[previous] = labels[0]
	current := labels[0]
	for move := 0; move < moves; move++ {
		a := links[current]
		b := links[a]
		c := links[b]
		destination := current - 1
		if destination == 0 {
			destination = total
		}
		for destination == a || destination == b || destination == c {
			destination--
			if destination == 0 {
				destination = total
			}
		}
		links[current] = links[c]
		links[c] = links[destination]
		links[destination] = a
		current = links[current]
	}
	return links
}
func Solve(source string, part int) string {
	if part == 2 {
		links := cups(source, 1000000, 10000000)
		return strconv.FormatInt(int64(links[1])*int64(links[links[1]]), 10)
	}
	links := cups(source, len(strings.TrimSpace(source)), 100)
	var answer strings.Builder
	for label := links[1]; label != 1; label = links[label] {
		answer.WriteString(strconv.Itoa(label))
	}
	return answer.String()
}
func Check() {
	links := cups("389125467", 9, 10)
	if links[1] != 9 || links[9] != 2 || Solve("389125467", 1) != "67384529" || cups("1234", 4, 1)[1] != 2 {
		panic("Self-check failed")
	}
}
