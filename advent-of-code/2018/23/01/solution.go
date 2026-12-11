package main

import (
	"fmt"
	"os"
	"regexp"
	"strconv"
	"strings"
)

func solve(source string) int {
	re := regexp.MustCompile(`^pos=<(-?\d+),(-?\d+),(-?\d+)>, r=(\d+)$`)
	bots := [][4]int64{}
	best := 0
	// shortcut: bot values fit +/-10^15, use checked wider arithmetic for larger coordinates.
	for _, line := range strings.Split(source, "\n") {
		line = strings.TrimSpace(line)
		if line == "" {
			continue
		}
		m := re.FindStringSubmatch(line)
		if m == nil {
			panic("Invalid bot")
		}
		var b [4]int64
		for i := range b {
			v, e := strconv.ParseInt(m[i+1], 10, 64)
			if e != nil {
				panic(e)
			}
			if v < -1000000000000000 || v > 1000000000000000 {
				panic("Bot values must be within +/-10^15")
			}
			b[i] = v
		}
		bots = append(bots, b)
		if b[3] > bots[best][3] {
			best = len(bots) - 1
		}
	}
	if len(bots) == 0 {
		panic("No bots")
	}
	count := 0
	for _, b := range bots {
		var d int64
		for k := 0; k < 3; k++ {
			v := b[k] - bots[best][k]
			if v < 0 {
				v = -v
			}
			d += v
		}
		if d <= bots[best][3] {
			count++
		}
	}
	return count
}
func main() {
	if solve("pos=<-10,0,0>, r=0\npos=<-10,0,0>, r=0\npos=<1,0,0>, r=0") != 2 || solve("pos=<-5,-5,-5>, r=1\npos=<-4,-5,-5>, r=0") != 2 || solve("pos=<5,0,0>, r=0\npos=<2,0,0>, r=0") != 1 {
		panic("Bot test")
	}
	b, e := os.ReadFile("../input.txt")
	if e != nil {
		panic(e)
	}
	fmt.Printf("Go: %d\n", solve(string(b)))
}
