package main

import (
	"fmt"
	"os"
	"regexp"
	"strconv"
	"strings"
)

var instruction = regexp.MustCompile(`^(turn on|turn off|toggle) ([0-9]+),([0-9]+) through ([0-9]+),([0-9]+)$`)

func solve(source string) int64 {
	lights := make([]int, 1000000)
	for _, line := range strings.Split(source, "\n") {
		line = strings.TrimSpace(line)
		if line == "" {
			continue
		}
		match := instruction.FindStringSubmatch(line)
		if match == nil {
			panic("invalid instruction: " + line)
		}
		var coordinates [4]int
		for i := range coordinates {
			value, err := strconv.Atoi(match[i+2])
			if err != nil {
				panic(err)
			}
			coordinates[i] = value
		}
		x1, y1, x2, y2 := coordinates[0], coordinates[1], coordinates[2], coordinates[3]
		if !(0 <= x1 && x1 <= x2 && x2 < 1000 && 0 <= y1 && y1 <= y2 && y2 < 1000) {
			panic("invalid rectangle: " + line)
		}
		for y := y1; y <= y2; y++ {
			for x := x1; x <= x2; x++ {
				i := y*1000 + x
				switch match[1] {
				case "turn on":
					lights[i] = 1
				case "turn off":
					lights[i] = 0
				case "toggle":
					lights[i] = 1 - lights[i]
				}
			}
		}
	}
	var total int64
	for _, value := range lights {
		total += int64(value)
	}
	return total
}

func check(condition bool) {
	if !condition {
		panic("self-check failed")
	}
}

func main() {
	check(solve("turn on 0,0 through 999,999") == 1000000)
	check(solve("toggle 0,0 through 999,0") == 1000)
	check(solve("turn on 0,0 through 999,999\nturn off 499,499 through 500,500") == 999996)
	check(solve("turn on 999,999 through 999,999\ntoggle 999,999 through 999,999") == 0)
	check(solve("") == 0)
	input, err := os.ReadFile("../input.txt")
	if err != nil {
		panic(err)
	}
	fmt.Printf("Go: %d\n", solve(string(input)))
}
