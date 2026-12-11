package main

import (
	"fmt"
	"math"
	"os"
	"regexp"
	"strconv"
	"strings"
)

func highScore(players, last int) uint64 {
	if players <= 0 || last < 0 || last == math.MaxInt {
		panic("invalid game")
	}
	before, after, scores := make([]int, last+1), make([]int, last+1), make([]uint64, players)
	current := 0
	for marble := 1; marble <= last; marble++ {
		if marble%23 != 0 {
			left := after[current]
			right := after[left]
			before[marble], after[marble] = left, right
			after[left], before[right], current = marble, marble, marble
		} else {
			for range 7 {
				current = before[current]
			}
			player := (marble - 1) % players
			add := uint64(marble) + uint64(current)
			if scores[player] > math.MaxUint64-add {
				panic("score overflow")
			}
			scores[player] += add
			after[before[current]], before[after[current]] = after[current], before[current]
			current = after[current]
		}
	}
	var best uint64
	for _, score := range scores {
		if score > best {
			best = score
		}
	}
	return best
}
func number(text string) int {
	n, err := strconv.Atoi(text)
	if err != nil {
		panic(err)
	}
	return n
}
func solve(source string) uint64 {
	m := regexp.MustCompile(`^([0-9]+) players; last marble is worth ([0-9]+) points$`).FindStringSubmatch(strings.TrimSpace(source))
	if m == nil {
		panic("invalid marble game")
	}
	last := number(m[2])
	if last > math.MaxInt/100 {
		panic("marble count overflow")
	}
	return highScore(number(m[1]), last*100)
}
func main() {
	if highScore(9, 25) != 32 || highScore(10, 1618) != 8317 || highScore(13, 7999) != 146373 || solve("9 players; last marble is worth 25 points") != 22563 {
		panic("marble assertions")
	}
	input, err := os.ReadFile("../input.txt")
	if err != nil {
		panic(err)
	}
	fmt.Printf("Go: %d\n", solve(string(input)))
}
