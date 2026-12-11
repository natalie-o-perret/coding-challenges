package main

import (
	"fmt"
	"math/big"
	"os"
	"strings"
)

func solve(source string) *big.Int {
	var twos, threes int64
	for _, identifier := range strings.Fields(source) {
		counts := [26]int{}
		for _, c := range []byte(identifier) {
			if c < 'a' || c > 'z' {
				panic("invalid ID")
			}
			counts[c-'a']++
		}
		two, three := false, false
		for _, count := range counts {
			two = two || count == 2
			three = three || count == 3
		}
		if two {
			twos++
		}
		if three {
			threes++
		}
	}
	return new(big.Int).Mul(big.NewInt(twos), big.NewInt(threes))
}

func main() {
	if solve("abcdef bababc abbcde abcccd aabcdd abcdee ababab").String() != "12" || solve("aaaa").Sign() != 0 {
		panic("assertion failed")
	}
	input, err := os.ReadFile("../input.txt")
	if err != nil {
		panic(err)
	}
	fmt.Println("Go:", solve(string(input)))
}
