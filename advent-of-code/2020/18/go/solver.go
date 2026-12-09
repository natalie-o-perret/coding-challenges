package solver

import (
	"math/big"
	"strings"
)

type parser struct {
	text     string
	at       int
	advanced bool
}

func (p *parser) space() {
	for p.at < len(p.text) && (p.text[p.at] == ' ' || p.text[p.at] == '\t' || p.text[p.at] == '\r') {
		p.at++
	}
}
func (p *parser) expression(minimum int) *big.Int {
	p.space()
	if p.at == len(p.text) {
		panic("Missing operand")
	}
	var value *big.Int
	if p.text[p.at] == '(' {
		p.at++
		value = p.expression(0)
		p.space()
		if p.at == len(p.text) || p.text[p.at] != ')' {
			panic("Missing parenthesis")
		}
		p.at++
	} else {
		start := p.at
		for p.at < len(p.text) && p.text[p.at] >= '0' && p.text[p.at] <= '9' {
			p.at++
		}
		if start == p.at {
			panic("Expected number")
		}
		value = new(big.Int)
		value.SetString(p.text[start:p.at], 10)
	}
	for {
		p.space()
		if p.at == len(p.text) {
			break
		}
		op := p.text[p.at]
		if op != '+' && op != '*' {
			break
		}
		precedence := 1
		if p.advanced && op == '+' {
			precedence = 2
		}
		if precedence < minimum {
			break
		}
		p.at++
		right := p.expression(precedence + 1)
		if op == '+' {
			value.Add(value, right)
		} else {
			value.Mul(value, right)
		}
	}
	return value
}
func Solve(source string, part int) string {
	source = strings.TrimRight(source, "\r\n")
	if source == "" {
		panic("Expected expressions")
	}
	total := new(big.Int)
	for _, line := range strings.Split(source, "\n") {
		p := parser{text: line, advanced: part == 2}
		value := p.expression(0)
		p.space()
		if p.at != len(line) {
			panic("Trailing tokens")
		}
		total.Add(total, value)
	}
	return total.String()
}
func Check() {
	if Solve("1 + 2 * 3 + 4 * 5 + 6", 1) != "71" || Solve("1 + 2 * 3 + 4 * 5 + 6", 2) != "231" || Solve("12 * (3 + 4)", 2) != "84" {
		panic("Self-check failed")
	}
}
