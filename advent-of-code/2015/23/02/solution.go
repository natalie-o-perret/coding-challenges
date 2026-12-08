package main

import (
	"fmt"
	"math/big"
	"os"
	"strconv"
	"strings"
)

type instruction struct {
	op     string
	reg    int
	offset int64
}

func register(name string) int {
	switch name {
	case "a":
		return 0
	case "b":
		return 1
	default:
		panic("invalid register")
	}
}
func offset(text string) int64 {
	value, err := strconv.ParseInt(text, 10, 64)
	if err != nil {
		panic(err)
	}
	return value
}

func execute(source string, initialA int64) [2]big.Int {
	program := []instruction{}
	for _, line := range strings.Split(source, "\n") {
		parts := strings.Fields(strings.ReplaceAll(line, ",", " "))
		if len(parts) == 0 {
			continue
		}
		op := parts[0]
		switch {
		case (op == "hlf" || op == "tpl" || op == "inc") && len(parts) == 2:
			program = append(program, instruction{op, register(parts[1]), 0})
		case op == "jmp" && len(parts) == 2:
			program = append(program, instruction{op, 0, offset(parts[1])})
		case (op == "jie" || op == "jio") && len(parts) == 3:
			program = append(program, instruction{op, register(parts[1]), offset(parts[2])})
		default:
			panic("invalid instruction")
		}
	}
	if initialA < 0 {
		panic("negative register")
	}
	registers := [2]big.Int{}
	registers[0].SetInt64(initialA)
	one, three := big.NewInt(1), big.NewInt(3)
	for ip := int64(0); ip >= 0 && ip < int64(len(program)); {
		ins := program[ip]
		r := &registers[ins.reg]
		step := int64(1)
		switch ins.op {
		case "hlf":
			r.Rsh(r, 1)
		case "tpl":
			r.Mul(r, three)
		case "inc":
			r.Add(r, one)
		case "jmp":
			step = ins.offset
		case "jie":
			if r.Bit(0) == 0 {
				step = ins.offset
			}
		case "jio":
			if r.Cmp(one) == 0 {
				step = ins.offset
			}
		}
		next := ip + step
		if (step > 0 && next < ip) || (step < 0 && next > ip) {
			panic("instruction pointer overflow")
		}
		ip = next
	}
	return registers
}

func check(source string, initial, a, b int64) {
	r := execute(source, initial)
	if r[0].Cmp(big.NewInt(a)) != 0 || r[1].Cmp(big.NewInt(b)) != 0 {
		panic("interpreter test failed")
	}
}

func main() {
	check("inc a\njio a, +2\ntpl a\ninc a\n", 0, 2, 0)
	check("inc a\ntpl a\ninc a\nhlf a\njio a, +2\njmp -2\ninc b\n", 0, 1, 1)
	check("jie a, +2\ninc b\ninc b\n", 0, 0, 1)
	check("jie a, +2\ninc b\ninc b\n", 1, 1, 2)
	check("jmp -1\ninc b\n", 0, 0, 0)
	check("jio a, +2\ninc b\ninc b\n", 0, 0, 2)
	check("jio a, +2\ninc b\ninc b\n", 1, 1, 1)
	input, err := os.ReadFile("../input.txt")
	if err != nil {
		panic(err)
	}
	result := execute(string(input), 1)
	fmt.Printf("Go: %s\n", result[1].String())
}
