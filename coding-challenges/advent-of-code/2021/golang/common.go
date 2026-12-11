package aoc2021

import (
	"fmt"
	"math"
	"os"
	"strconv"
	"strings"
)

func require(ok bool, message string) {
	if !ok {
		panic(message)
	}
}

func number(text string) int {
	value, err := strconv.Atoi(strings.TrimSpace(text))
	if err != nil {
		panic(err)
	}
	return value
}

func answer(value int) string { return strconv.Itoa(value) }

func lines(source string) []string {
	result := []string{}
	for _, line := range strings.Split(strings.ReplaceAll(source, "\r\n", "\n"), "\n") {
		if strings.TrimSpace(line) != "" {
			result = append(result, strings.TrimSpace(line))
		}
	}
	return result
}

func csv(source string) []int {
	result := []int{}
	for _, text := range strings.Split(strings.TrimSpace(source), ",") {
		result = append(result, number(text))
	}
	return result
}

func grid(source, allowed string) []string {
	rows := lines(source)
	require(len(rows) > 0, "empty grid")
	for _, row := range rows {
		require(len(row) == len(rows[0]), "ragged grid")
		for _, character := range row {
			require(strings.ContainsRune(allowed, character), "invalid grid cell")
		}
	}
	return rows
}

func plus(a, b int) int {
	require(!((b > 0 && a > math.MaxInt-b) || (b < 0 && a < math.MinInt-b)), "integer addition overflow")
	return a + b
}

func minus(a, b int) int {
	require(!((b > 0 && a < math.MinInt+b) || (b < 0 && a > math.MaxInt+b)), "integer subtraction overflow")
	return a - b
}

func times(a, b int) int {
	if a == 0 || b == 0 {
		return 0
	}
	require(!(a == math.MinInt && b == -1 || b == math.MinInt && a == -1), "integer multiplication overflow")
	value := a * b
	require(value/b == a, "integer multiplication overflow")
	return value
}

func abs(value int) int {
	require(value != math.MinInt, "integer absolute value overflow")
	if value < 0 {
		return -value
	}
	return value
}

func sign(value int) int {
	if value < 0 {
		return -1
	}
	if value > 0 {
		return 1
	}
	return 0
}

type point struct{ x, y int }
type point3 struct{ x, y, z int }

func Run(solve func(string) string, sample, expected string) {
	if got := solve(sample); got != expected {
		panic(fmt.Sprintf("example: got %s, expected %s", got, expected))
	}
	input, err := os.ReadFile("../input.txt")
	if err != nil {
		panic(err)
	}
	fmt.Println("Go:", solve(string(input)))
}

func neighbours(p point, width, height int) []point {
	result := []point{}
	for _, q := range []point{{p.x - 1, p.y}, {p.x + 1, p.y}, {p.x, p.y - 1}, {p.x, p.y + 1}} {
		if q.x >= 0 && q.y >= 0 && q.x < width && q.y < height {
			result = append(result, q)
		}
	}
	return result
}
