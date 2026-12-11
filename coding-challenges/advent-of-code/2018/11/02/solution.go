package main

import (
	"fmt"
	"math"
	"os"
	"strconv"
	"strings"
)

func bestSquare(serial int64, maximum int) string {
	if serial < 0 || serial > math.MaxInt64/310-93000 {
		panic("serial out of range")
	}
	sat := make([]int, 301*301)
	for y := 1; y <= 300; y++ {
		for x := 1; x <= 300; x++ {
			rack := int64(x + 10)
			power := int((rack*int64(y)+serial)*rack/100%10) - 5
			i := y*301 + x
			sat[i] = power + sat[i-301] + sat[i-1] - sat[i-302]
		}
	}
	best, bx, by, bs := -1000000, 0, 0, 0
	start := 1
	if maximum == 3 {
		start = 3
	}
	for size := start; size <= maximum; size++ {
		for y := size; y <= 300; y++ {
			for x := size; x <= 300; x++ {
				i := y*301 + x
				power := sat[i] - sat[i-size*301] - sat[i-size] + sat[i-size*302]
				if power > best {
					best, bx, by, bs = power, x-size+1, y-size+1, size
				}
			}
		}
	}
	if maximum == 3 {
		return fmt.Sprintf("%d,%d", bx, by)
	}
	return fmt.Sprintf("%d,%d,%d", bx, by, bs)
}
func solve(source string) string {
	n, err := strconv.ParseInt(strings.TrimSpace(source), 10, 64)
	if err != nil {
		panic(err)
	}
	return bestSquare(n, 300)
}
func main() {
	if bestSquare(18, 3) != "33,45" || solve("18") != "90,269,16" || solve("42") != "232,251,12" {
		panic("grid assertions")
	}
	input, err := os.ReadFile("../input.txt")
	if err != nil {
		panic(err)
	}
	fmt.Printf("Go: %s\n", solve(string(input)))
}
