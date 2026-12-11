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
func checkedMultiply(a, b int64) int64 {
	if a == 0 || b == 0 {
		return 0
	}
	if (a == -1<<63 && b == -1) || (b == -1<<63 && a == -1) {
		panic("integer overflow")
	}
	n := a * b
	if n/b != a {
		panic("integer overflow")
	}
	return n
}
func number(s string) int64 {
	n, err := strconv.ParseInt(s, 10, 64)
	if err != nil {
		panic(err)
	}
	return n
}
func solve(source string, part int) string {
	n := number(strings.TrimSpace(source))
	if n < 1 {
		panic("nonpositive address")
	}
	if part == 1 {
		r := int64(0)
		for checkedMultiply(checkedAdd(checkedMultiply(2, r), 1), checkedAdd(checkedMultiply(2, r), 1)) < n {
			r++
		}
		if r == 0 {
			return "0"
		}
		d := (checkedMultiply(checkedAdd(checkedMultiply(2, r), 1), checkedAdd(checkedMultiply(2, r), 1))-n)%(2*r) - r
		if d < 0 {
			d = -d
		}
		return strconv.FormatInt(r+d, 10)
	}
	cells := map[[2]int]int64{{0, 0}: 1}
	x, y, length := 0, 0, 1
	directions := [][2]int{{1, 0}, {0, 1}, {-1, 0}, {0, -1}}
	for {
		for d, v := range directions {
			for k := 0; k < length; k++ {
				x += v[0]
				y += v[1]
				sum := int64(0)
				for ox := -1; ox <= 1; ox++ {
					for oy := -1; oy <= 1; oy++ {
						sum = checkedAdd(sum, cells[[2]int{x + ox, y + oy}])
					}
				}
				if sum > n {
					return strconv.FormatInt(sum, 10)
				}
				cells[[2]int{x, y}] = sum
			}
			if d%2 == 1 {
				length++
			}
		}
	}
}
func main() {
	if solve("1", 2) != "2" {
		panic("edge case failed")
	}
	if solve("12", 2) != "23" {
		panic("edge case failed")
	}
	if solve("23", 2) != "25" {
		panic("sample failed")
	}
	data, err := os.ReadFile("../input.txt")
	if err != nil {
		panic(err)
	}
	fmt.Println("Go:", solve(string(data), 2))
}
