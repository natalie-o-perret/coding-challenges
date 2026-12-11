package main

import (
	"fmt"
	"os"
	"strconv"
	"strings"
)

func checkedAdd(a, b int64) int64 {
	if (b > 0 && a > (1<<63-1)-b) || (b < 0 && a < (-1<<63)-b) {
		panic("integer overflow")
	}
	return a + b
}
func checkedNegate(a int64) int64 {
	if a == -1<<63 {
		panic("integer overflow")
	}
	return -a
}
func number(s string) int64 {
	n, err := strconv.ParseInt(s, 10, 64)
	if err != nil {
		panic(err)
	}
	return n
}
func solve(source string, part int) string {
	registers := map[string]int64{}
	highest := int64(0)
	for _, line := range strings.Split(strings.TrimSpace(source), "\n") {
		f := strings.Fields(line)
		if len(f) != 7 || f[3] != "if" {
			panic("invalid instruction")
		}
		name, operation, condition, op := f[0], f[1], f[4], f[5]
		if operation != "inc" && operation != "dec" {
			panic("invalid operation")
		}
		if _, ok := registers[name]; !ok {
			registers[name] = 0
		}
		if _, ok := registers[condition]; !ok {
			registers[condition] = 0
		}
		a, b := registers[condition], number(f[6])
		yes := false
		switch op {
		case ">":
			yes = a > b
		case "<":
			yes = a < b
		case ">=":
			yes = a >= b
		case "<=":
			yes = a <= b
		case "==":
			yes = a == b
		case "!=":
			yes = a != b
		default:
			panic("invalid comparison")
		}
		amount := number(f[2])
		if yes {
			if operation == "dec" {
				amount = checkedNegate(amount)
			}
			registers[name] = checkedAdd(registers[name], amount)
			if registers[name] > highest {
				highest = registers[name]
			}
		}
	}
	if part == 1 {
		first := true
		for _, v := range registers {
			if first || v > highest {
				highest = v
			}
			first = false
		}
	}
	return strconv.FormatInt(highest, 10)
}
func main() {
	if solve("a dec 1 if b == 0", 1) != "0" {
		panic("edge case failed")
	}
	if solve("a inc 5 if a == 0\na dec 10 if a == 5", 1) != "-5" {
		panic("edge case failed")
	}
	if solve("b inc 5 if a > 1\na inc 1 if b < 5\nc dec -10 if a >= 1\nc inc -20 if c == 10", 1) != "1" {
		panic("sample failed")
	}
	data, err := os.ReadFile("../input.txt")
	if err != nil {
		panic(err)
	}
	fmt.Println("Go:", solve(string(data), 1))
}
