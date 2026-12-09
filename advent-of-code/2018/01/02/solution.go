package main

import (
	"fmt"
	"math/big"
	"os"
	"sort"
	"strings"
)

type row struct {
	residue, value *big.Int
	index          int
}

func solve(source string) *big.Int {
	fields := strings.Fields(source)
	if len(fields) == 0 {
		panic("empty frequency list")
	}
	values := make([]*big.Int, 0, len(fields))
	prefixes := make([]*big.Int, 0, len(fields))
	total := new(big.Int)
	for _, field := range fields {
		value, ok := new(big.Int).SetString(field, 10)
		if !ok {
			panic("invalid frequency")
		}
		prefixes = append(prefixes, new(big.Int).Set(total))
		values = append(values, value)
		total.Add(total, value)
	}
	if total.Sign() == 0 {
		seen := map[string]bool{"0": true}
		frequency := new(big.Int)
		for _, value := range values {
			frequency.Add(frequency, value)
			if seen[frequency.String()] {
				return frequency
			}
			seen[frequency.String()] = true
		}
	}
	direction := big.NewInt(int64(total.Sign()))
	step := new(big.Int).Abs(total)
	// Only neighbouring prefix levels in a residue can give the earliest repeat.
	rows := make([]row, len(prefixes))
	for i, prefix := range prefixes {
		value := new(big.Int).Mul(prefix, direction)
		rows[i] = row{new(big.Int).Mod(value, step), value, i}
	}
	sort.Slice(rows, func(i, j int) bool {
		if c := rows[i].residue.Cmp(rows[j].residue); c != 0 {
			return c < 0
		}
		if c := rows[i].value.Cmp(rows[j].value); c != 0 {
			return c < 0
		}
		return rows[i].index < rows[j].index
	})
	var previous *row
	var bestTime, answer *big.Int
	for i := range rows {
		current := &rows[i]
		if previous != nil && previous.residue.Cmp(current.residue) == 0 {
			time := big.NewInt(int64(current.index))
			same := previous.value.Cmp(current.value) == 0
			if !same {
				time.Sub(current.value, previous.value).Quo(time, step).Mul(time, big.NewInt(int64(len(values)))).Add(time, big.NewInt(int64(previous.index)))
			}
			if bestTime == nil || time.Cmp(bestTime) < 0 {
				bestTime = time
				answer = new(big.Int).Mul(current.value, direction)
			}
			if same {
				continue
			}
		}
		previous = current
	}
	return answer
}

func main() {
	for _, test := range []struct{ input, want string }{{"+1\n-2\n+3\n+1", "2"}, {"+3\n+3\n+4\n-2\n-4", "10"}, {"-3\n-3\n-4\n+2\n+4", "-10"}, {"+1\n-1", "0"}} {
		if got := solve(test.input); got == nil || got.String() != test.want {
			panic("assertion failed")
		}
	}
	if solve("+1") != nil {
		panic("expected no repeat")
	}
	if solve("+1000000000\n-999999999").String() != "1000000000" || solve("-1000000000\n+999999999").String() != "-1000000000" {
		panic("assertion failed")
	}
	input, err := os.ReadFile("../input.txt")
	if err != nil {
		panic(err)
	}
	answer := solve(string(input))
	if answer == nil {
		panic("frequency never repeats")
	}
	fmt.Println("Go:", answer)
}
