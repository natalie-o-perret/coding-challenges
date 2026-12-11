package main

import (
	"fmt"
	day20 "github.com/natalie-o-perret/coding-challenges/advent-of-code/2017/20/native"
	"os"
)

func main() {
	if day20.Closest("p=<0,0,0>, v=<2,0,0>, a=<0,0,0>\np=<99999,0,0>, v=<1,0,0>, a=<0,0,0>") != 1 || day20.Survivors("p=<0,0,0>, v=<1,0,0>, a=<0,0,0>\np=<4000,0,0>, v=<-1,0,0>, a=<0,0,0>") != 0 {
		panic("Particle test")
	}
	source, e := os.ReadFile("../input.txt")
	if e != nil {
		panic(e)
	}
	fmt.Println("Go:", day20.Survivors(string(source)))
}
