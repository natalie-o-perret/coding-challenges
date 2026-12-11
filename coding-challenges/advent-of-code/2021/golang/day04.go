package aoc2021

import "strings"

func Day04(source string, part int) string {
	rows := lines(source)
	require(len(rows) > 1 && (len(rows)-1)%5 == 0, "invalid bingo boards")
	draws := csv(rows[0])
	boards := [][25]int{}
	for start := 1; start < len(rows); start += 5 {
		board := [25]int{}
		for y := 0; y < 5; y++ {
			fields := strings.Fields(rows[start+y])
			require(len(fields) == 5, "invalid bingo row")
			for x, field := range fields {
				board[y*5+x] = number(field)
			}
		}
		boards = append(boards, board)
	}
	marked, won := map[int]bool{}, map[int]bool{}
	last := 0
	for _, draw := range draws {
		marked[draw] = true
		for i, board := range boards {
			if won[i] {
				continue
			}
			win := false
			for x := 0; x < 5; x++ {
				row, column := true, true
				for y := 0; y < 5; y++ {
					row = row && marked[board[x*5+y]]
					column = column && marked[board[y*5+x]]
				}
				win = win || row || column
			}
			if win {
				won[i] = true
				total := 0
				for _, value := range board {
					if !marked[value] {
						total = plus(total, value)
					}
				}
				last = times(total, draw)
				if part == 1 {
					return answer(last)
				}
			}
		}
		if len(won) == len(boards) {
			return answer(last)
		}
	}
	panic("not all required boards won")
}
