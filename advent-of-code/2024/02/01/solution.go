package main

import (
	"fmt"
	"math/big"
	"os"
	"strconv"
	"strings"
)

func lines(s string) []string {
	s = strings.TrimSpace(strings.ReplaceAll(s, "\r", ""))
	if s == "" {
		return nil
	}
	return strings.Split(s, "\n")
}
func number(s string) int64 {
	n, e := strconv.ParseInt(strings.TrimSpace(s), 10, 64)
	if e != nil {
		panic(e)
	}
	return n
}
func safe(row []int64) bool {
	for _, sign := range []int64{-1, 1} {
		ok := true
		for i := 1; i < len(row); i++ {
			d := new(big.Int).Sub(big.NewInt(row[i]), big.NewInt(row[i-1]))
			d.Mul(d, big.NewInt(sign))
			if d.Cmp(big.NewInt(1)) < 0 || d.Cmp(big.NewInt(3)) > 0 {
				ok = false
				break
			}
		}
		if ok {
			return true
		}
	}
	return false
}
func solve(source string, part2 bool) int64 {
	total := int64(0)
	for _, line := range lines(source) {
		row := []int64{}
		for _, n := range strings.Fields(line) {
			row = append(row, number(n))
		}
		ok := safe(row)
		if part2 && !ok {
			for i := range row {
				candidate := append([]int64{}, row[:i]...)
				candidate = append(candidate, row[i+1:]...)
				if safe(candidate) {
					ok = true
					break
				}
			}
		}
		if ok {
			total++
		}
	}
	return total
}

func main() {
	if solve("1 2 3\n3 2 1\n1 5 6\n1 2 7 3\n1 1\n", false) != 2 || solve("1 2 3\n3 2 1\n1 5 6\n1 2 7 3\n1 1\n", true) != 5 {
		panic("example assertion failed")
	}
	s, e := os.ReadFile("../input.txt")
	if e != nil {
		panic(e)
	}
	fmt.Printf("Go: %d\n", solve(string(s), false))
}
