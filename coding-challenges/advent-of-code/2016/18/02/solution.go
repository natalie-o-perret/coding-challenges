package main

import (
	"fmt"
	"math/big"
	"math/bits"
	"os"
	"strings"
)

func solve(source string, rows int) uint64 {
	text := strings.TrimSpace(source)
	if text == "" || rows < 0 {
		panic("Invalid row")
	}
	for _, c := range text {
		if c != '.' && c != '^' {
			panic("Invalid tile")
		}
	}
	binary := strings.NewReplacer(".", "0", "^", "1").Replace(text)
	row, ok := new(big.Int).SetString(binary, 2)
	if !ok {
		panic("Invalid row")
	}
	mask := new(big.Int).Sub(new(big.Int).Lsh(big.NewInt(1), uint(len(text))), big.NewInt(1))
	var left, right big.Int
	var safe uint64
	for i := 0; i < rows; i++ {
		traps := 0
		for _, word := range row.Bits() {
			traps += bits.OnesCount(uint(word))
		}
		safe += uint64(len(text) - traps)
		left.Lsh(row, 1)
		right.Rsh(row, 1)
		row.And(row.Xor(&left, &right), mask)
	}
	return safe
}
func main() {
	if solve(".^^.^.^^^^", 10) != 38 || solve("^", 2) != 1 || solve("^"+strings.Repeat(".", 63)+"^", 2) != 126 {
		panic("Assertion failed")
	}
	input, err := os.ReadFile("../input.txt")
	if err != nil {
		panic(err)
	}
	fmt.Printf("Go: %d\n", solve(string(input), 400000))
}
