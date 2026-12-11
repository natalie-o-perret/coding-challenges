package main

import (
	"fmt"
	"os"
	"strconv"
	"strings"
)

type branch struct {
	write     bool
	direction int64
	next      string
}

func field(line, prefix, suffix string) string {
	if !strings.HasPrefix(line, prefix) || !strings.HasSuffix(line, suffix) {
		panic("Invalid blueprint")
	}
	return line[len(prefix) : len(line)-len(suffix)]
}
func checksum(source string) int {
	rows := []string{}
	for _, line := range strings.Split(source, "\n") {
		if s := strings.TrimSpace(line); s != "" {
			rows = append(rows, s)
		}
	}
	if len(rows) < 2 || (len(rows)-2)%9 != 0 {
		panic("Invalid blocks")
	}
	state := field(rows[0], "Begin in state ", ".")
	steps, e := strconv.ParseInt(field(rows[1], "Perform a diagnostic checksum after ", " steps."), 10, 64)
	if e != nil || steps < 0 {
		panic("Invalid steps")
	}
	rules := map[string][2]branch{}
	for offset := 2; offset < len(rows); offset += 9 {
		name := field(rows[offset], "In state ", ":")
		if _, ok := rules[name]; ok || name == "" {
			panic("Duplicate or empty state")
		}
		var branches [2]branch
		for value := 0; value < 2; value++ {
			i := offset + 1 + 4*value
			if rows[i] != fmt.Sprintf("If the current value is %d:", value) {
				panic("Invalid branch")
			}
			write := field(rows[i+1], "- Write the value ", ".")
			if write != "0" && write != "1" {
				panic("Invalid write")
			}
			move := field(rows[i+2], "- Move one slot to the ", ".")
			direction := int64(1)
			if move == "left" {
				direction = -1
			} else if move != "right" {
				panic("Invalid direction")
			}
			branches[value] = branch{write == "1", direction, field(rows[i+3], "- Continue with state ", ".")}
		}
		rules[name] = branches
	}
	if _, ok := rules[state]; !ok {
		panic("Undefined state")
	}
	for _, pair := range rules {
		for _, b := range pair {
			if _, ok := rules[b.next]; !ok {
				panic("Undefined state")
			}
		}
	}
	tape := map[int64]bool{}
	position := int64(0)
	for i := int64(0); i < steps; i++ {
		value := 0
		if tape[position] {
			value = 1
		}
		b := rules[state][value]
		if b.write {
			tape[position] = true
		} else {
			delete(tape, position)
		}
		position += b.direction
		state = b.next
	}
	return len(tape)
}
func main() {
	if checksum("Begin in state A.\nPerform a diagnostic checksum after 2 steps.\nIn state A:\nIf the current value is 0:\n- Write the value 1.\n- Move one slot to the right.\n- Continue with state A.\nIf the current value is 1:\n- Write the value 0.\n- Move one slot to the left.\n- Continue with state A.") != 2 {
		panic("Blueprint test")
	}
	source, e := os.ReadFile("../input.txt")
	if e != nil {
		panic(e)
	}
	fmt.Println("Go:", checksum(string(source)))
}
