package aoc2021

import (
	"slices"
	"strings"
)

func Day10(source string, part int) string {
	opening, closing := "([{<", ")]}>"
	corrupt := 0
	scores := []int{}
	for _, line := range lines(source) {
		for i := range line {
			require(strings.IndexByte(opening+closing, line[i]) >= 0, "invalid bracket")
		}
		stack := []byte{}
		bad := false
		for i := range line {
			c := line[i]
			if strings.IndexByte(opening, c) >= 0 {
				stack = append(stack, c)
			} else {
				index := strings.IndexByte(closing, c)
				require(index >= 0, "invalid bracket")
				if len(stack) == 0 || stack[len(stack)-1] != opening[index] {
					corrupt = plus(corrupt, []int{3, 57, 1197, 25137}[index])
					bad = true
					break
				}
				stack = stack[:len(stack)-1]
			}
		}
		if !bad && len(stack) > 0 {
			score := 0
			for i := len(stack) - 1; i >= 0; i-- {
				score = plus(times(score, 5), strings.IndexByte(opening, stack[i])+1)
			}
			scores = append(scores, score)
		}
	}
	if part == 1 {
		return answer(corrupt)
	}
	require(len(scores) > 0, "no incomplete lines")
	slices.Sort(scores)
	return answer(scores[len(scores)/2])
}
