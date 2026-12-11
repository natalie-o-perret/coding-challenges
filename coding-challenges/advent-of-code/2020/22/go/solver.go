package solver

import (
	"fmt"
	"strconv"
	"strings"
)

func game(left, right []int, recursive bool) (int, []int) {
	left = append([]int(nil), left...)
	right = append([]int(nil), right...)
	seen := map[string]bool{}
	for len(left) > 0 && len(right) > 0 {
		state := fmt.Sprint(left, "/", right)
		if seen[state] {
			if !recursive {
				panic("Non-terminating ordinary combat")
			}
			return 1, left
		}
		seen[state] = true
		a, b := left[0], right[0]
		left, right = left[1:], right[1:]
		winner := 2
		if recursive && a <= len(left) && b <= len(right) {
			winner, _ = game(left[:a], right[:b], true)
		} else if a > b {
			winner = 1
		}
		if winner == 1 {
			left = append(left, a, b)
		} else {
			right = append(right, b, a)
		}
	}
	if len(left) > 0 {
		return 1, left
	}
	return 2, right
}
func Solve(source string, part int) string {
	blocks := strings.Split(strings.TrimSpace(strings.ReplaceAll(source, "\r\n", "\n")), "\n\n")
	if len(blocks) != 2 {
		panic("Expected two players")
	}
	decks := [][]int{}
	all := map[int]bool{}
	for player, block := range blocks {
		lines := strings.Split(block, "\n")
		if len(lines) < 2 || lines[0] != fmt.Sprintf("Player %d:", player+1) {
			panic("Invalid player")
		}
		deck := []int{}
		for _, s := range lines[1:] {
			if s == "" {
				panic("Empty card")
			}
			for _, c := range s {
				if c < '0' || c > '9' {
					panic("Invalid card")
				}
			}
			n, err := strconv.Atoi(s)
			if err != nil || n <= 0 || all[n] {
				panic("Invalid or duplicate card")
			}
			all[n] = true
			deck = append(deck, n)
		}
		decks = append(decks, deck)
	}
	_, deck := game(decks[0], decks[1], part == 2)
	var answer uint64
	for i, card := range deck {
		product := uint64(len(deck)-i) * uint64(card)
		if uint64(card) != product/uint64(len(deck)-i) || answer+product < answer {
			panic("Score overflow")
		}
		answer += product
	}
	return strconv.FormatUint(answer, 10)
}
func Check() {
	text := "Player 1:\n9\n2\n6\n3\n1\n\nPlayer 2:\n5\n8\n4\n7\n10"
	if Solve(text, 1) != "306" || Solve(text, 2) != "291" {
		panic("Self-check failed")
	}
	winner, _ := game([]int{43, 19}, []int{2, 29, 14}, true)
	if winner != 1 {
		panic("Repeat rule failed")
	}
}
