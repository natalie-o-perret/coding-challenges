package aoc2021

import (
	"regexp"
	"strings"
)

func Day13(source string, part int) string {
	dotPattern := regexp.MustCompile(`^(-?\d+),(-?\d+)$`)
	foldPattern := regexp.MustCompile(`^fold along ([xy])=(-?\d+)$`)
	dots := map[point]bool{}
	folds := []struct {
		axis     string
		position int
	}{}
	for _, line := range lines(source) {
		if fields := dotPattern.FindStringSubmatch(line); fields != nil {
			dots[point{number(fields[1]), number(fields[2])}] = true
		} else if fields := foldPattern.FindStringSubmatch(line); fields != nil {
			folds = append(folds, struct {
				axis     string
				position int
			}{fields[1], number(fields[2])})
		} else {
			panic("invalid dot or fold")
		}
	}
	require(len(dots) > 0 && len(folds) > 0, "missing dots or folds")
	if part == 1 {
		folds = folds[:1]
	}
	for _, fold := range folds {
		next := map[point]bool{}
		for p := range dots {
			if fold.axis == "x" && p.x > fold.position {
				p.x = minus(fold.position, minus(p.x, fold.position))
			}
			if fold.axis == "y" && p.y > fold.position {
				p.y = minus(fold.position, minus(p.y, fold.position))
			}
			next[p] = true
		}
		dots = next
	}
	if part == 1 {
		return answer(len(dots))
	}
	minX, minY, maxX, maxY := 0, 0, 0, 0
	for p := range dots {
		minX = min(minX, p.x)
		minY = min(minY, p.y)
		maxX = max(maxX, p.x)
		maxY = max(maxY, p.y)
	}
	rows := []string{}
	for y := minY; y <= maxY; y++ {
		var row strings.Builder
		for x := minX; x <= maxX; x++ {
			if dots[point{x, y}] {
				row.WriteByte('#')
			} else {
				row.WriteByte('.')
			}
		}
		rows = append(rows, row.String())
	}
	return strings.Join(rows, "\n")
}
