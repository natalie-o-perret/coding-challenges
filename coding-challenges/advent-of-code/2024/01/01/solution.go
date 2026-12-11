package main

import (
	"fmt"
	"math/big"
	"os"
	"sort"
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
func addChecked(a, b int64) int64 {
	n := new(big.Int).Add(big.NewInt(a), big.NewInt(b))
	if !n.IsInt64() {
		panic("answer overflow")
	}
	return n.Int64()
}
func mulChecked(a, b int64) int64 {
	n := new(big.Int).Mul(big.NewInt(a), big.NewInt(b))
	if !n.IsInt64() {
		panic("answer overflow")
	}
	return n.Int64()
}
func solve(source string, part2 bool) int64 {
	a, b := []int64{}, []int64{}
	for _, line := range lines(source) {
		fields := strings.Fields(line)
		if len(fields) != 2 {
			panic("expected two columns")
		}
		a = append(a, number(fields[0]))
		b = append(b, number(fields[1]))
	}
	sort.Slice(a, func(i, j int) bool { return a[i] < a[j] })
	sort.Slice(b, func(i, j int) bool { return b[i] < b[j] })
	counts := map[int64]int64{}
	for _, n := range b {
		counts[n]++
	}
	total := int64(0)
	for i, n := range a {
		if part2 {
			total = addChecked(total, mulChecked(n, counts[n]))
		} else {
			d := new(big.Int).Sub(big.NewInt(n), big.NewInt(b[i]))
			d.Abs(d)
			if !d.IsInt64() {
				panic("overflow")
			}
			total = addChecked(total, d.Int64())
		}
	}
	return total
}

func main() {
	if solve("1 3\n2 2\n3 3\n", false) != 2 || solve("1 3\n2 2\n3 3\n", true) != 8 {
		panic("example assertion failed")
	}
	s, e := os.ReadFile("../input.txt")
	if e != nil {
		panic(e)
	}
	fmt.Printf("Go: %d\n", solve(string(s), false))
}
