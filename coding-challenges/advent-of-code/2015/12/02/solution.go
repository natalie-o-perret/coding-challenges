package main

import (
	"encoding/json"
	"fmt"
	"io"
	"math"
	"os"
	"strings"
)

func add(a, b int64) int64 {
	if b > 0 && a > math.MaxInt64-b || b < 0 && a < math.MinInt64-b {
		panic("JSON sum overflow")
	}
	return a + b
}

func total(value any) int64 {
	var sum int64
	switch value := value.(type) {
	case json.Number:
		number, err := value.Int64()
		if err != nil {
			panic("Expected a signed 64-bit JSON integer: " + err.Error())
		}
		return number
	case []any:
		for _, child := range value {
			sum = add(sum, total(child))
		}
	case map[string]any:
		for _, child := range value {
			if text, ok := child.(string); ok && text == "red" {
				return 0
			}
		}
		for _, child := range value {
			sum = add(sum, total(child))
		}
	}
	return sum
}

func solve(source string) int64 {
	decoder := json.NewDecoder(strings.NewReader(source))
	decoder.UseNumber()
	var value any
	if err := decoder.Decode(&value); err != nil {
		panic(err)
	}
	var extra any
	if err := decoder.Decode(&extra); err != io.EOF {
		panic("Expected one JSON document")
	}
	return total(value)
}

func main() {
	for source, expected := range map[string]int64{
		`{"a":[1,{"b":"red","c":2},3],"d":4}`: 8,
		`[-1,{"2":"3","x":4},true,null]`:      3,
		`["red",1,5]`:                         6,
		`{"red":5,"a":"6"}`:                   5,
		`{"x":"r\u0065d","n":9}`:              0,
		`{"a":{"x":"red","n":2},"n":3}`:       3,
		`-7`:                                  -7,
		`[]`:                                  0,
	} {
		if solve(source) != expected {
			panic("JSON self-check failed: " + source)
		}
	}
	func() {
		defer func() {
			if recover() == nil {
				panic("Fractional numbers must be rejected")
			}
		}()
		solve("[1.5]")
	}()
	input, err := os.ReadFile("../input.txt")
	if err != nil {
		panic(err)
	}
	fmt.Printf("Go: %d\n", solve(string(input)))
}
