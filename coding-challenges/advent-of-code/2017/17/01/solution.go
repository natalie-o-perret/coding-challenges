package main

import (
	"fmt"
	"os"
	"strconv"
	"strings"
)

func spinlock(step, count int) int {
	if step < 0 || count < 0 {
		panic("Negative step or count")
	}
	buffer := []int{0}
	position := 0
	for value := 1; value <= count; value++ {
		position = (position+step%len(buffer))%len(buffer) + 1
		buffer = append(buffer, 0)
		copy(buffer[position+1:], buffer[position:])
		buffer[position] = value
	}
	return buffer[(position+1)%len(buffer)]
}
func main() {
	if spinlock(3, 2017) != 638 || spinlock(0, 3) != 0 {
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
	fmt.Println("Go:", spinlock(step, 2017))
}
