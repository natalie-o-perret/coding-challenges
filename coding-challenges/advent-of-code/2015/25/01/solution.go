package main

import (
	"fmt"
	"math/big"
	"os"
	"strings"
)

func positive(text string) (*big.Int, error) {
	if text == "" {
		return nil, fmt.Errorf("missing coordinate")
	}
	for _, c := range text {
		if c < '0' || c > '9' {
			return nil, fmt.Errorf("row and column must be positive integers")
		}
	}
	value, ok := new(big.Int).SetString(text, 10)
	if !ok || value.Sign() <= 0 {
		return nil, fmt.Errorf("row and column must be positive")
	}
	return value, nil
}

func parse(text string) (*big.Int, *big.Int, error) {
	pair := strings.Fields(text)
	if len(pair) == 2 {
		row, err1 := positive(pair[0])
		column, err2 := positive(pair[1])
		if err1 == nil && err2 == nil {
			return row, column, nil
		}
	}
	words := strings.FieldsFunc(strings.ToLower(text), func(c rune) bool {
		return !(c >= 'a' && c <= 'z' || c >= '0' && c <= '9' || c == '-' || c == '+')
	})
	var row, column *big.Int
	for i, word := range words {
		var destination **big.Int
		switch word {
		case "row":
			destination = &row
		case "column":
			destination = &column
		default:
			continue
		}
		if *destination != nil || i+1 == len(words) {
			return nil, nil, fmt.Errorf("expected exactly one row and one column")
		}
		value, err := positive(words[i+1])
		if err != nil {
			return nil, nil, err
		}
		*destination = value
	}
	if row == nil || column == nil {
		return nil, nil, fmt.Errorf("expected one row and one column, or two integers")
	}
	return row, column, nil
}

func code(row, column *big.Int) (*big.Int, error) {
	if row.Sign() <= 0 || column.Sign() <= 0 {
		return nil, fmt.Errorf("row and column must be positive")
	}
	diagonal := new(big.Int).Sub(new(big.Int).Add(row, column), big.NewInt(2))
	index := new(big.Int).Mul(diagonal, new(big.Int).Add(diagonal, big.NewInt(1)))
	index.Div(index, big.NewInt(2))
	index.Add(index, new(big.Int).Sub(column, big.NewInt(1)))
	modulus := big.NewInt(33554393)
	answer := new(big.Int).Exp(big.NewInt(252533), index, modulus)
	answer.Mul(answer, big.NewInt(20151125)).Mod(answer, modulus)
	return answer, nil
}

func main() {
	for _, test := range [][3]int64{{1, 1, 20151125}, {2, 1, 31916031}, {1, 2, 18749137}, {6, 6, 27995004}} {
		answer, err := code(big.NewInt(test[0]), big.NewInt(test[1]))
		if err != nil || answer.Int64() != test[2] {
			panic("code assertion failed")
		}
	}
	for _, test := range []struct {
		text        string
		row, column int64
	}{{"row 6, column 6", 6, 6}, {" 2\n1 ", 2, 1}, {"Ignore 17: column 2, row 1.", 1, 2}} {
		row, column, err := parse(test.text)
		if err != nil || row.Int64() != test.row || column.Int64() != test.column {
			panic("parse assertion failed")
		}
	}
	for _, invalid := range []string{"", "0 1", "-1 2", "1 2 3", "row 1", "row -1, column 2", "row 1, column 0", "row 1, row 2, column 3", "row 1x, column 2"} {
		if _, _, err := parse(invalid); err == nil {
			panic("expected invalid coordinates to fail")
		}
	}
	for _, pair := range [][2]int64{{0, 1}, {1, 0}, {-1, 2}} {
		if _, err := code(big.NewInt(pair[0]), big.NewInt(pair[1])); err == nil {
			panic("expected invalid coordinates to fail")
		}
	}
	data, err := os.ReadFile("../input.txt")
	if err != nil {
		panic(err)
	}
	row, column, err := parse(string(data))
	if err != nil {
		panic(err)
	}
	answer, err := code(row, column)
	if err != nil {
		panic(err)
	}
	fmt.Printf("Go: %s\n", answer)
}
