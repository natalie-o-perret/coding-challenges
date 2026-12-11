package main

import (
	"fmt"
	"math"
	"os"
	"path/filepath"
	"runtime"
	"sort"
	"strconv"
	"strings"

	"github.com/natalie-o-perret/coding-challenges/advent-of-code/aocgo"
)

func calculateRibbon(dimensions string) (int, error) {
	parts := strings.Split(dimensions, "x")
	if len(parts) != 3 {
		return 0, fmt.Errorf("expected three dimensions, got %q", dimensions)
	}
	var dims [3]int
	for i, part := range parts {
		dimension, err := strconv.Atoi(part)
		if err != nil {
			return 0, err
		}
		if dimension <= 0 {
			return 0, fmt.Errorf("dimension must be positive, got %q", part)
		}
		dims[i] = dimension
	}
	sort.Ints(dims[:])
	l, w, h := dims[0], dims[1], dims[2]
	if l > math.MaxInt/2-w {
		return 0, fmt.Errorf("ribbon amount overflows int")
	}
	perimeter := 2 * (l + w)
	if l > math.MaxInt/w || l*w > (math.MaxInt-perimeter)/h {
		return 0, fmt.Errorf("ribbon amount overflows int")
	}
	return perimeter + l*w*h, nil
}

func main() {
	if ribbon, err := calculateRibbon("2x3x4"); err != nil || ribbon != 34 {
		panic("Test failed: 2x3x4")
	}
	if ribbon, err := calculateRibbon("1x1x10"); err != nil || ribbon != 14 {
		panic("Test failed: 1x1x10")
	}
	for _, invalid := range []string{"", "2x3", "2x3x4x5", "2x0x4", "2x-3x4", "2xthree x4", "2x3x4junk", strconv.Itoa(math.MaxInt) + "x1x1"} {
		if _, err := calculateRibbon(invalid); err == nil {
			panic("Test failed: accepted invalid dimensions " + invalid)
		}
	}

	_, filename, _, ok := runtime.Caller(0)
	if !ok {
		panic("cannot locate solution.go")
	}
	scriptDir := filepath.Dir(filename)
	inputPath := filepath.Join(scriptDir, "..", "input.txt")
	data, err := os.ReadFile(inputPath)
	if err != nil {
		panic(err)
	}
	amounts, err := aocgo.Input(data).Lines(calculateRibbon)
	if err != nil {
		panic(err)
	}

	total := 0
	for _, amount := range amounts {
		if amount > math.MaxInt-total {
			panic("total ribbon amount overflows int")
		}
		total += amount
	}
	fmt.Printf("Go: %d\n", total)
}
