package main

import (
	"fmt"
	"os"
	"strconv"
	"strings"
)

func afterZero(step, count int) int {
	if step < 0 || count < 0 {
		panic("Negative step or count")
	}
	position, answer := 0, 0
	for value := 1; value <= count; value++ {
		position = (position+step%value)%value + 1
		if position == 1 {
			answer = value
		}
	}
	return answer
}
func main() {
	if afterZero(3, 9) != 9 || afterZero(0, 9) != 1 {
		panic("Spinlock test")
	}
	data, err := os.ReadFile("../input.txt")
	if err != nil {
		panic(err)
	}
	step, err := strconv.Atoi(strings.TrimSpace(string(data)))
	if err != nil {
		panic(err)
	}
	fmt.Println("Go:", afterZero(step, 50000000))
}
