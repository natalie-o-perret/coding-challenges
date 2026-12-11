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

func countHousesWithRobo(directions string) int {
	positions := [2]point{}
	visited := map[point]bool{{}: true}

	for i, char := range directions {
		position := &positions[i%len(positions)]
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
		visited[*position] = true
	}

	return len(visited)
}

func main() {
	if countHousesWithRobo("") != 1 || countHousesWithRobo(">") != 2 {
		panic("Test failed: starting house or single move")
	}
	if countHousesWithRobo("^v") != 3 {
		panic("Test failed: countHousesWithRobo(\"^v\") != 3")
	}
	if countHousesWithRobo("^>v<") != 3 {
		panic("Test failed: countHousesWithRobo(\"^>v<\") != 3")
	}
	if countHousesWithRobo("^v^v^v^v^v") != 11 {
		panic("Test failed: countHousesWithRobo(\"^v^v^v^v^v\") != 11")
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

	result := countHousesWithRobo(directions)
	fmt.Printf("Go: %d\n", result)
}
