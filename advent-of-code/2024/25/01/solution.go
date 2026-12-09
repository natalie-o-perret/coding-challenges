package main

import (
	"fmt"
	"os"
	"strings"
)

func solve(source string) int64 {
	locks, keys := [][5]int{}, [][5]int{}
	for _, block := range strings.Split(strings.TrimSpace(strings.ReplaceAll(source, "\r", "")), "\n\n") {
		rows := strings.Split(block, "\n")
		if len(rows) != 7 {
			panic("invalid schematic height")
		}
		for _, row := range rows {
			if len(row) != 5 || strings.Trim(row, "#.") != "" {
				panic("invalid row")
			}
		}
		lock := rows[0] == "#####" && rows[6] == "....."
		key := rows[0] == "....." && rows[6] == "#####"
		if !lock && !key {
			panic("invalid boundary")
		}
		profile := [5]int{}
		for x := 0; x < 5; x++ {
			gap := false
			for y := 0; y < 7; y++ {
				j := y
				if !lock {
					j = 6 - y
				}
				if rows[j][x] == '.' {
					gap = true
				} else {
					if gap {
						panic("non-contiguous column")
					}
					profile[x]++
				}
			}
			profile[x]--
		}
		if lock {
			locks = append(locks, profile)
		} else {
			keys = append(keys, profile)
		}
	}
	var answer int64
	for _, l := range locks {
		for _, k := range keys {
			fits := true
			for i := 0; i < 5; i++ {
				if l[i]+k[i] > 5 {
					fits = false
				}
			}
			if fits {
				answer++
			}
		}
	}
	return answer
}

func main() {
	if solve("#####\n.....\n.....\n.....\n.....\n.....\n.....\n\n.....\n.....\n.....\n.....\n.....\n.....\n#####") != 1 {
		panic("fit test")
	}
	if solve("#####\n#####\n#####\n#####\n#####\n#####\n.....\n\n.....\n.....\n.....\n.....\n.....\n#####\n#####") != 0 {
		panic("collision test")
	}
	input, err := os.ReadFile("../input.txt")
	if err != nil {
		panic(err)
	}
	fmt.Printf("Go: %d\n", solve(string(input)))
}
