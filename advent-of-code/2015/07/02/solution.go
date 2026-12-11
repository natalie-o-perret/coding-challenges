package main

import (
	"fmt"
	"os"
	"regexp"
	"strconv"
	"strings"
)

var wirePattern = regexp.MustCompile(`^[a-z]+$`)
var numberPattern = regexp.MustCompile(`^[0-9]+$`)

func checkOperand(value string) {
	if wirePattern.MatchString(value) {
		return
	}
	if _, err := strconv.ParseUint(value, 10, 16); err != nil || !numberPattern.MatchString(value) {
		panic("invalid operand: " + value)
	}
}

func parse(source string) map[string][]string {
	circuit := map[string][]string{}
	for _, line := range strings.Split(source, "\n") {
		tokens := strings.Fields(line)
		if len(tokens) == 0 {
			continue
		}
		if len(tokens) < 3 || tokens[len(tokens)-2] != "->" || !wirePattern.MatchString(tokens[len(tokens)-1]) {
			panic("invalid instruction: " + line)
		}
		expression, wire := tokens[:len(tokens)-2], tokens[len(tokens)-1]
		switch {
		case len(expression) == 1:
			checkOperand(expression[0])
		case len(expression) == 2 && expression[0] == "NOT":
			checkOperand(expression[1])
		case len(expression) == 3 && (expression[1] == "AND" || expression[1] == "OR" || expression[1] == "LSHIFT" || expression[1] == "RSHIFT"):
			checkOperand(expression[0])
			checkOperand(expression[2])
		default:
			panic("invalid expression: " + line)
		}
		if _, exists := circuit[wire]; exists {
			panic("duplicate wire: " + wire)
		}
		circuit[wire] = expression
	}
	return circuit
}

func evaluate(circuit map[string][]string) map[string]uint16 {
	cache := map[string]uint16{}
	visiting := map[string]bool{}
	var resolve func(string) uint16
	resolve = func(wire string) uint16 {
		if literal, err := strconv.ParseUint(wire, 10, 16); err == nil {
			return uint16(literal)
		}
		if value, exists := cache[wire]; exists {
			return value
		}
		expression, exists := circuit[wire]
		if !exists {
			panic("missing wire: " + wire)
		}
		if visiting[wire] {
			panic("circuit cycle at " + wire)
		}
		visiting[wire] = true
		var value uint16
		switch len(expression) {
		case 1:
			value = resolve(expression[0])
		case 2:
			value = ^resolve(expression[1])
		case 3:
			left, right := resolve(expression[0]), resolve(expression[2])
			switch expression[1] {
			case "AND":
				value = left & right
			case "OR":
				value = left | right
			case "LSHIFT":
				value = left << right
			case "RSHIFT":
				value = left >> right
			}
		}
		delete(visiting, wire)
		cache[wire] = value
		return value
	}
	for wire := range circuit {
		resolve(wire)
	}
	return cache
}

func solve(source string) uint16 {
	circuit := parse(source)
	first, exists := evaluate(circuit)["a"]
	if !exists {
		panic("missing wire: a")
	}
	circuit["b"] = []string{strconv.Itoa(int(first))}
	return evaluate(circuit)["a"]
}

func check(condition bool) {
	if !condition {
		panic("self-check failed")
	}
}

func main() {
	sample := evaluate(parse("123 -> x\n456 -> y\nx AND y -> d\nx OR y -> e\nx LSHIFT 2 -> f\ny RSHIFT 2 -> g\nNOT x -> h\nNOT y -> i"))
	for i, wire := range []string{"d", "e", "f", "g", "h", "i"} {
		check(sample[wire] == []uint16{72, 507, 492, 114, 65412, 65079}[i])
	}
	check(solve("b LSHIFT 1 -> a\n1 -> b") == 4)
	check(solve("65535 LSHIFT 1 -> a") == 65534)
	check(solve("1 LSHIFT 16 -> a") == 0)
	check(solve("NOT 65535 -> a") == 0)
	input, err := os.ReadFile("../input.txt")
	if err != nil {
		panic(err)
	}
	fmt.Printf("Go: %d\n", solve(string(input)))
}
