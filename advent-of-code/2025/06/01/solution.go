package main

import (
	"fmt"
	"math/big"
	"os"
	"strings"
)

func solve(source string) *big.Int {
	rows := strings.Split(strings.TrimRight(strings.ReplaceAll(source, "\r\n", "\n"), "\n"), "\n")
	if len(rows) < 2 {
		panic("empty worksheet")
	}
	for i, row := range rows {
		for _, c := range row {
			if i == len(rows)-1 {
				if c != ' ' && c != '+' && c != '*' {
					panic("invalid operator")
				}
			} else if c != ' ' && (c < '0' || c > '9') {
				panic("invalid number")
			}
		}
	}
	ops := strings.Fields(rows[len(rows)-1])
	if len(ops) == 0 {
		panic("empty worksheet")
	}
	for _, op := range ops {
		if op != "+" && op != "*" {
			panic("invalid operator")
		}
	}
	data := [][]*big.Int{}
	for _, row := range rows[:len(rows)-1] {
		fields := strings.Fields(row)
		if len(fields) != len(ops) {
			panic("ragged worksheet")
		}
		numbers := []*big.Int{}
		for _, field := range fields {
			n, ok := new(big.Int).SetString(field, 10)
			if !ok {
				panic("invalid number")
			}
			numbers = append(numbers, n)
		}
		data = append(data, numbers)
	}
	total := new(big.Int)
	for col, op := range ops {
		value := new(big.Int)
		if op == "*" {
			value.SetInt64(1)
		}
		for _, row := range data {
			if op == "+" {
				value.Add(value, row[col])
			} else {
				value.Mul(value, row[col])
			}
		}
		total.Add(total, value)
	}
	return total
}

func main() {
	if solve(" 12   3\n  4  25\n +   * \n").String() != "91" || solve("1 0\n2 3\n+ *\n").String() != "3" {
		panic("assertion failed")
	}
	source, err := os.ReadFile("../input.txt")
	if err != nil {
		panic(err)
	}
	fmt.Printf("Go: %s\n", solve(string(source)))
}
