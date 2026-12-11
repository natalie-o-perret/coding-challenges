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
	width := 0
	for i, row := range rows {
		width = max(width, len(row))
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
	for i, row := range rows {
		rows[i] = row + strings.Repeat(" ", width-len(row))
	}
	total, values, ops, problems := new(big.Int), []*big.Int{}, "", 0
	for col := 0; col <= width; col++ {
		blank := true
		if col < width {
			for _, row := range rows {
				if row[col] != ' ' {
					blank = false
				}
			}
		}
		if blank {
			if len(values) != 0 || ops != "" {
				if len(values) == 0 || len(ops) != 1 {
					panic("expected one operator per problem")
				}
				value := new(big.Int)
				if ops == "*" {
					value.SetInt64(1)
				}
				for _, n := range values {
					if ops == "+" {
						value.Add(value, n)
					} else {
						value.Mul(value, n)
					}
				}
				total.Add(total, value)
				values = nil
				ops = ""
				problems++
			}
		} else {
			digits := ""
			for _, row := range rows[:len(rows)-1] {
				if row[col] != ' ' {
					digits += string(row[col])
				}
			}
			if digits != "" {
				n, ok := new(big.Int).SetString(digits, 10)
				if !ok {
					panic("invalid number")
				}
				values = append(values, n)
			}
			if rows[len(rows)-1][col] != ' ' {
				ops += string(rows[len(rows)-1][col])
			}
		}
	}
	if problems == 0 {
		panic("empty worksheet")
	}
	return total
}

func main() {
	if solve(" 12   3\n  4  25\n +   * \n").String() != "95" || solve("1 0\n2 3\n+ *\n").String() != "15" {
		panic("assertion failed")
	}
	source, err := os.ReadFile("../input.txt")
	if err != nil {
		panic(err)
	}
	fmt.Printf("Go: %s\n", solve(string(source)))
}
