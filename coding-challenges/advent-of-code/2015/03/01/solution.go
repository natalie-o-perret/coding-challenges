package main

import (
	"fmt"
	"os"
	"path/filepath"
	"runtime"
	"strings"
)

type point struct {
	x, y int
}

func countHouses(directions string) int {
	position := point{}
	visited := map[point]bool{position: true}

	for _, char := range directions {
		switch char {
		case '^':
			position.y++
		case 'v':
			position.y--
		case '>':
			position.x++
		case '<':
			position.x--
		default:
			panic(fmt.Sprintf("invalid direction %q", char))
		}
		visited[position] = true
	}

	return len(visited)
}

func main() {
	if countHouses("") != 1 {
		panic("Test failed: starting house")
	}
	if countHouses(">") != 2 {
		panic("Test failed: countHouses(\">\") != 2")
	}
	if countHouses("^>v<") != 4 {
		panic("Test failed: countHouses(\"^>v<\") != 4")
	}
	if countHouses("^v^v^v^v^v") != 2 {
		panic("Test failed: countHouses(\"^v^v^v^v^v\") != 2")
	}

	_, filename, _, ok := runtime.Caller(0)
	if !ok {
		panic("cannot locate solution.go")
	}
	dir := filepath.Dir(filename)
	inputPath := filepath.Join(dir, "..", "input.txt")
	content, err := os.ReadFile(inputPath)
	if err != nil {
		panic(err)
	}
	directions := strings.TrimSpace(string(content))

	result := countHouses(directions)
	fmt.Printf("Go: %d\n", result)
}
