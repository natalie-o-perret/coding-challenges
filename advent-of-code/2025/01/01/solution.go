package main

import (
	"fmt"
	"os"
	"strconv"
	"strings"
)

func password(source string, clicks bool) int64 {
	var position, total int64 = 50, 0
	text := strings.TrimRight(source, "\r\n")
	if text == "" {
		return 0
	}
	for _, raw := range strings.Split(text, "\n") {
		line := strings.TrimRight(raw, "\r")
		if len(line) < 2 || (line[0] != 'L' && line[0] != 'R') {
			panic("invalid rotation")
		}
		for _, c := range line[1:] {
			if c < '0' || c > '9' {
				panic("invalid distance")
			}
		}
		distance, err := strconv.ParseInt(line[1:], 10, 64)
		if err != nil {
			panic(err)
		}
		remainder := distance % 100
		crossings := distance / 100
		if (line[0] == 'R' && position+remainder >= 100) || (line[0] == 'L' && position > 0 && remainder >= position) {
			crossings++
		}
		if line[0] == 'L' {
			remainder = -remainder
		}
		position = (position + remainder + 100) % 100
		increment := int64(0)
		if clicks {
			increment = crossings
		} else if position == 0 {
			increment = 1
		}
		if total > (1<<63-1)-increment {
			panic("password overflow")
		}
		total += increment
	}
	return total
}

func main() {
	example := "L50\nL100\nR200\nL0\nR1\nL101\nR1000"
	if password(example, false) != 6 || password(example, true) != 16 || password("L50\nL0\nR0\nL1\nR1", true) != 2 || password("R1050", true) != 11 || password("L1050", true) != 11 || password("", true) != 0 {
		panic("password assertions failed")
	}
	input, err := os.ReadFile("../input.txt")
	if err != nil {
		panic(err)
	}
	fmt.Printf("Go: %d\n", password(string(input), false))
}
