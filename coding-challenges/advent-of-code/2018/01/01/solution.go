package main

import (
	"fmt"
	"math/big"
	"os"
	"strings"
)

func solve(source string) *big.Int {
	fields := strings.Fields(source)
	if len(fields) == 0 {
		panic("empty frequency list")
	}
	total := new(big.Int)
	for _, field := range fields {
		value, ok := new(big.Int).SetString(field, 10)
		if !ok {
			panic("invalid frequency")
		}
		total.Add(total, value)
	}
	return total
}

func main() {
	if solve("+1\n-2\n+3\n+1").String() != "3" || solve("-4\n+4").Sign() != 0 {
		panic("assertion failed")
	}
	input, err := os.ReadFile("../input.txt")
	if err != nil {
		panic(err)
	}
	fmt.Println("Go:", solve(string(input)))
}
