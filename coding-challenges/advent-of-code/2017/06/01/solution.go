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
func number(s string) int64 {
	n, err := strconv.ParseInt(s, 10, 64)
	if err != nil {
		panic(err)
	}
	return n
}
func solve(source string, part int) string {
	banks := []int64{}
	for _, s := range strings.Fields(source) {
		v := number(s)
		if v < 0 {
			panic("negative bank")
		}
		banks = append(banks, v)
	}
	if len(banks) == 0 {
		panic("empty banks")
	}
	seen := map[string]int64{}
	steps := int64(0)
	for {
		key := fmt.Sprint(banks)
		if first, ok := seen[key]; ok {
			if part == 2 {
				steps -= first
			}
			return strconv.FormatInt(steps, 10)
		}
		seen[key] = steps
		index := 0
		for i, v := range banks {
			if v > banks[index] {
				index = i
			}
		}
		blocks := banks[index]
		banks[index] = 0
		for i := range banks {
			banks[i] = checkedAdd(banks[i], blocks/int64(len(banks)))
		}
		for k := int64(1); k <= blocks%int64(len(banks)); k++ {
			banks[(index+int(k))%len(banks)]++
		}
		steps++
	}
}
func main() {
	if solve("0", 1) != "1" {
		panic("edge case failed")
	}
	if solve("1 1", 1) != "2" {
		panic("edge case failed")
	}
	if solve("0 2 7 0", 1) != "5" {
		panic("sample failed")
	}
	data, err := os.ReadFile("../input.txt")
	if err != nil {
		panic(err)
	}
	fmt.Println("Go:", solve(string(data), 1))
}
