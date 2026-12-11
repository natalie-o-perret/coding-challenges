package aoc2021

import (
	"math/big"
	"strconv"
	"strings"
)

type aluState [4]string

func register(name string) int {
	if len(name) != 1 {
		return -1
	}
	return strings.IndexByte("wxyz", name[0])
}

func parseALU(source string) [][]string {
	result := [][]string{}
	inputs := 0
	for _, line := range lines(source) {
		fields := strings.Fields(line)
		require(len(fields) >= 2 && register(fields[1]) >= 0, "invalid ALU target")
		operation := fields[0]
		if operation == "inp" {
			require(len(fields) == 2, "invalid inp")
			inputs++
		} else {
			require(len(fields) == 3 && (operation == "add" || operation == "mul" || operation == "div" || operation == "mod" || operation == "eql"), "invalid ALU instruction")
			if register(fields[2]) < 0 {
				_, ok := new(big.Int).SetString(fields[2], 10)
				require(ok, "invalid ALU operand")
			}
		}
		result = append(result, fields)
	}
	require(inputs > 0, "ALU program needs input")
	return result
}

func aluExecute(program [][]string, inputs []int, initial aluState) (aluState, bool) {
	values := [4]*big.Int{}
	for i, text := range initial {
		var ok bool
		values[i], ok = new(big.Int).SetString(text, 10)
		require(ok, "invalid ALU state")
	}
	cursor := 0
	for _, instruction := range program {
		operation, target := instruction[0], register(instruction[1])
		left := values[target]
		if operation == "inp" {
			if cursor >= len(inputs) || inputs[cursor] < 1 || inputs[cursor] > 9 {
				return aluState{}, false
			}
			left.SetInt64(int64(inputs[cursor]))
			cursor++
			continue
		}
		var right *big.Int
		if index := register(instruction[2]); index >= 0 {
			right = values[index]
		} else {
			right, _ = new(big.Int).SetString(instruction[2], 10)
		}
		switch operation {
		case "add":
			left.Add(left, right)
		case "mul":
			left.Mul(left, right)
		case "div":
			if right.Sign() == 0 {
				return aluState{}, false
			}
			left.Quo(left, right)
		case "mod":
			if left.Sign() < 0 || right.Sign() <= 0 {
				return aluState{}, false
			}
			left.Rem(left, right)
		case "eql":
			comparison := left.Cmp(right)
			left.SetInt64(0)
			if comparison == 0 {
				left.SetInt64(1)
			}
		}
	}
	if cursor != len(inputs) {
		return aluState{}, false
	}
	state := aluState{}
	for i, value := range values {
		state[i] = value.String()
	}
	return state, true
}

func monadModel(program [][]string, largest bool) (string, bool) {
	pattern := []string{"inp w", "mul x 0", "add x z", "mod x 26", "", "", "eql x w", "eql x 0", "mul y 0", "add y 25", "mul y x", "add y 1", "mul z y", "mul y 0", "add y w", "", "mul y x", "add z y"}
	if len(program)%18 != 0 {
		return "", false
	}
	parameters := [][3]int{}
	for offset := 0; offset < len(program); offset += 18 {
		block := program[offset : offset+18]
		for i, expected := range pattern {
			if expected != "" && strings.Join(block[i], " ") != expected {
				return "", false
			}
		}
		if strings.Join(block[4][:2], " ") != "div z" || strings.Join(block[5][:2], " ") != "add x" || strings.Join(block[15][:2], " ") != "add y" {
			return "", false
		}
		parameter := [3]int{}
		for j, index := range []int{4, 5, 15} {
			if len(block[index]) != 3 {
				return "", false
			}
			value, err := strconv.Atoi(block[index][2])
			if err != nil {
				return "", false
			}
			parameter[j] = value
		}
		a, b, c := parameter[0], parameter[1], parameter[2]
		if (a != 1 && a != 26) || c < 0 || c > 16 || a == 1 && !(b > 9 || b <= -25) {
			return "", false
		}
		parameters = append(parameters, parameter)
	}
	stack := [][2]int{}
	pairs := [][3]int{}
	for i, parameter := range parameters {
		if parameter[0] == 1 {
			stack = append(stack, [2]int{i, parameter[2]})
		} else {
			if len(stack) == 0 {
				return "", false
			}
			previous := stack[len(stack)-1]
			stack = stack[:len(stack)-1]
			pairs = append(pairs, [3]int{previous[0], i, plus(previous[1], parameter[1])})
		}
	}
	if len(stack) > 0 {
		return "", false
	}
	digits := make([]byte, len(parameters))
	for _, pair := range pairs {
		delta := pair[2]
		low, high := max(1, minus(1, delta)), min(9, minus(9, delta))
		require(low <= high, "MONAD has no accepted model number")
		value := low
		if largest {
			value = high
		}
		digits[pair[0]] = byte('0' + value)
		digits[pair[1]] = byte('0' + value + delta)
	}
	return string(digits), true
}

func Day24(source string, part int) string {
	program := parseALU(source)
	largest := part == 1
	model, fast := monadModel(program, largest)
	if !fast {
		first := 0
		for program[first][0] != "inp" {
			first++
		}
		initial, ok := aluExecute(program[:first], nil, aluState{"0", "0", "0", "0"})
		require(ok, "invalid ALU prelude")
		blocks := [][][]string{}
		for _, instruction := range program[first:] {
			if instruction[0] == "inp" {
				blocks = append(blocks, nil)
			}
			blocks[len(blocks)-1] = append(blocks[len(blocks)-1], instruction)
		}
		states := map[aluState]string{initial: ""}
		// Full-register state merging is exact for non-MONAD programs too.
		for _, block := range blocks {
			next := map[aluState]string{}
			for state, prefix := range states {
				for digit := 1; digit <= 9; digit++ {
					result, ok := aluExecute(block, []int{digit}, state)
					if !ok {
						continue
					}
					candidate := prefix + strconv.Itoa(digit)
					previous, exists := next[result]
					if !exists || largest && candidate > previous || !largest && candidate < previous {
						next[result] = candidate
					}
				}
			}
			states = next
		}
		for state, prefix := range states {
			if state[3] == "0" && (model == "" || largest && prefix > model || !largest && prefix < model) {
				model = prefix
			}
		}
		require(model != "", "ALU has no accepted model number")
	}
	digits := []int{}
	for _, c := range model {
		digits = append(digits, int(c-'0'))
	}
	result, ok := aluExecute(program, digits, aluState{"0", "0", "0", "0"})
	require(ok && result[3] == "0", "model failed ALU verification")
	return model
}
