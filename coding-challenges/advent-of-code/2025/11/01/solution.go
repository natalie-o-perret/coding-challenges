package main

import (
	"fmt"
	"math/big"
	"os"
	"strings"
)

func solve(source string, required bool) *big.Int {
	graph := map[string][]string{}
	valid := func(name string) bool {
		if name == "" {
			return false
		}
		for _, c := range name {
			if c < 'a' || c > 'z' {
				return false
			}
		}
		return true
	}
	for _, line := range strings.Split(source, "\n") {
		if strings.TrimSpace(line) == "" {
			continue
		}
		name, outputs, ok := strings.Cut(strings.TrimSuffix(line, "\r"), ":")
		if !ok || !valid(name) {
			panic("invalid device")
		}
		if _, exists := graph[name]; exists {
			panic("duplicate device")
		}
		children := strings.Fields(outputs)
		for _, child := range children {
			if !valid(child) {
				panic("invalid output")
			}
		}
		graph[name] = children
	}
	type state struct {
		node string
		seen uint8
	}
	memo := map[state]*big.Int{}
	visiting := map[state]bool{}
	var paths func(string, uint8) *big.Int
	paths = func(node string, seen uint8) *big.Int {
		if node == "dac" {
			seen |= 1
		}
		if node == "fft" {
			seen |= 2
		}
		if node == "out" {
			if !required || seen == 3 {
				return big.NewInt(1)
			}
			return big.NewInt(0)
		}
		key := state{node, seen}
		if result, ok := memo[key]; ok {
			return result
		}
		if visiting[key] {
			panic("cyclic device graph")
		}
		visiting[key] = true
		total := new(big.Int)
		for _, child := range graph[node] {
			total.Add(total, paths(child, seen))
		}
		delete(visiting, key)
		memo[key] = total
		return total
	}
	start := "you"
	if required {
		start = "svr"
	}
	return paths(start, 0)
}

func main() {
	if solve("you: a b\na: out\nb: out\n", false).String() != "2" ||
		solve("svr: dac\ndac: fft\nfft: out\n", true).String() != "1" ||
		solve("svr: fft\nfft: dac\ndac: out\n", true).String() != "1" ||
		solve("svr: fft\nfft: out\n", true).Sign() != 0 {
		panic("path tests failed")
	}
	input, err := os.ReadFile("../input.txt")
	if err != nil {
		panic(err)
	}
	fmt.Printf("Go: %s\n", solve(string(input), false))
}
