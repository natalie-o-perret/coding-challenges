package aoc2021

import (
	"encoding/json"
	"fmt"
	"math/rand"
	"os"
	"strings"
	"testing"
)

func TestExamples(t *testing.T) {
	source, err := os.ReadFile("../examples.json")
	if err != nil {
		t.Fatal(err)
	}
	var fixtures []struct {
		Day     int    `json:"day"`
		Input   string `json:"input"`
		Answers []any  `json:"answers"`
	}
	decoder := json.NewDecoder(strings.NewReader(string(source)))
	decoder.UseNumber()
	if err := decoder.Decode(&fixtures); err != nil {
		t.Fatal(err)
	}
	solvers := []func(string, int) string{Day01, Day02, Day03, Day04, Day05, Day06, Day07, Day08, Day09, Day10, Day11, Day12, Day13, Day14, Day15, Day16, Day17, Day18, Day19, Day20, Day21, Day22, Day23, Day24, Day25}
	for _, fixture := range fixtures {
		for part, expected := range fixture.Answers {
			t.Run(fmt.Sprintf("%02d/%02d/%v", fixture.Day, part+1, expected), func(t *testing.T) {
				if actual := solvers[fixture.Day-1](fixture.Input, part+1); actual != fmt.Sprint(expected) {
					t.Fatalf("got %s, expected %v", actual, expected)
				}
			})
		}
	}
}

func mustPanic(t *testing.T, run func()) {
	t.Helper()
	defer func() {
		if recover() == nil {
			t.Error("expected input guard")
		}
	}()
	run()
}

func TestInputGuards(t *testing.T) {
	for _, part := range []int{1, 2} {
		mustPanic(t, func() { Day12("start-A\nA-B\nB-end\n", part) })
		if Day12("start-A\nA-B\nstart-end\n", part) != "1" {
			t.Fatal("dead cave cycle changed finite paths")
		}
		mustPanic(t, func() { Day16("D2FE29", part) })
		mustPanic(t, func() { Day16("D2FE", part) })
		mustPanic(t, func() { Day17("target area: x=1..1, y=0..0", part) })
		mustPanic(t, func() { Day20(strings.Repeat("#", 512)+"\n\n.\n", part) })
	}
	if Enhance("#"+strings.Repeat(".", 511)+"\n\n.\n", 2) != "0" {
		t.Fatal("background toggle")
	}
	if Population("3,4,3,1,2", 18) != "26" {
		t.Fatal("short fish simulation")
	}
	mustPanic(t, func() { Day25(">.\n", 1) })
	state, ok := aluExecute(parseALU("inp x\nmul x -1\ndiv x 2\n"), []int{3}, aluState{"0", "0", "0", "0"})
	if !ok || state[1] != "-1" {
		t.Fatal("ALU division must truncate towards zero")
	}
}

func TestDownhillBasins(t *testing.T) {
	if Day09("01221012210", 1) != "3" || Day09("01221012210", 2) != "45" {
		t.Fatal("equal-height ridge joined distinct basins")
	}
	mustPanic(t, func() { Day09("0109010", 2) })
}

func TestAllScannerRotations(t *testing.T) {
	points := []point3{{0, 0, 0}, {1, 1, 1}, {2, 4, 8}, {3, 9, 4}, {4, 16, 18}, {5, 8, 10}, {6, 2, 9}, {7, 15, 21}, {8, 13, 6}, {9, 13, 16}, {10, 15, 11}, {11, 2, 20}}
	images := map[point3]bool{}
	for _, rotation := range properRotations() {
		images[rotated(point3{1, 2, 3}, rotation)] = true
		var source strings.Builder
		source.WriteString("--- scanner 0 ---\n")
		for _, p := range points {
			fmt.Fprintf(&source, "%d,%d,%d\n", p.x, p.y, p.z)
		}
		source.WriteString("\n--- scanner 1 ---\n")
		for _, p := range points {
			q := translated(rotated(p, rotation), point3{100, -50, 20})
			fmt.Fprintf(&source, "%d,%d,%d\n", q.x, q.y, q.z)
		}
		if Day19(source.String(), 1) != "12" || Day19(source.String(), 2) != "170" {
			t.Fatal("rotation alignment failed", rotation)
		}
	}
	if len(images) != 24 {
		t.Fatal("expected 24 distinct proper rotations")
	}
}

func TestALUPreludeAndFullMONAD(t *testing.T) {
	prelude := "add z 3\ninp w\nadd z w\nmod z 2\n"
	if Day24(prelude, 1) != "9" || Day24(prelude, 2) != "1" {
		t.Fatal("ALU prelude state was lost")
	}
	mustPanic(t, func() { Day24("add z 0\n", 1) })
	block := func(a, b, c int) string {
		return fmt.Sprintf("inp w\nmul x 0\nadd x z\nmod x 26\ndiv z %d\nadd x %d\neql x w\neql x 0\nmul y 0\nadd y 25\nmul y x\nadd y 1\nmul z y\nmul y 0\nadd y w\nadd y %d\nmul y x\nadd z y\n", a, b, c)
	}
	program := strings.Repeat(block(1, 11, 5), 7) + strings.Repeat(block(26, -5, 7), 7)
	if Day24(program, 1) != strings.Repeat("9", 14) || Day24(program, 2) != strings.Repeat("1", 14) {
		t.Fatal("full MONAD stack analysis")
	}
	changed := strings.Replace(block(1, 11, 5)+block(26, -3, 7), "add y 25", "add y 24", 1)
	if _, fast := monadModel(parseALU(changed), true); fast {
		t.Fatal("noncanonical block used MONAD analysis")
	}
	if Day24(changed, 1) != "79" || Day24(changed, 2) != "13" {
		t.Fatal("noncanonical ALU fallback")
	}
}

func TestProjectilesAgainstBruteForce(t *testing.T) {
	for x := -4; x <= 4; x++ {
		for y := -4; y <= 4; y++ {
			source := fmt.Sprintf("target area: x=%d..%d, y=%d..%d", x, x, y, y)
			infinite := false
			if y == 0 {
				for vx := -4; vx <= 4; vx++ {
					if sign(vx)*abs(vx)*(abs(vx)+1)/2 == x {
						infinite = true
					}
				}
			}
			if infinite {
				mustPanic(t, func() { Day17(source, 2) })
				continue
			}
			count, height := 0, 0
			for vx0 := -4; vx0 <= 4; vx0++ {
				for vy0 := -12; vy0 <= 12; vy0++ {
					px, py, vx, vy := 0, 0, vx0, vy0
					for step := 0; step < 32; step++ {
						px += vx
						py += vy
						vx -= sign(vx)
						vy--
						if px == x && py == y {
							count++
							if vy0 > 0 {
								height = max(height, vy0*(vy0+1)/2)
							}
							break
						}
					}
				}
			}
			if Day17(source, 1) != answer(height) || Day17(source, 2) != answer(count) {
				t.Fatalf("target %s, expected %d/%d", source, height, count)
			}
		}
	}
}

func TestCuboidsAgainstVoxels(t *testing.T) {
	random := rand.New(rand.NewSource(2021))
	for trial := 0; trial < 20; trial++ {
		active := map[point3]bool{}
		var source strings.Builder
		for step := 0; step < 20; step++ {
			bounds := [6]int{}
			for axis := 0; axis < 6; axis += 2 {
				a, b := random.Intn(7)-3, random.Intn(7)-3
				bounds[axis], bounds[axis+1] = min(a, b), max(a, b)
			}
			on := random.Intn(2) == 0
			command := "off"
			if on {
				command = "on"
			}
			fmt.Fprintf(&source, "%s x=%d..%d,y=%d..%d,z=%d..%d\n", command, bounds[0], bounds[1], bounds[2], bounds[3], bounds[4], bounds[5])
			for x := bounds[0]; x <= bounds[1]; x++ {
				for y := bounds[2]; y <= bounds[3]; y++ {
					for z := bounds[4]; z <= bounds[5]; z++ {
						p := point3{x, y, z}
						if on {
							active[p] = true
						} else {
							delete(active, p)
						}
					}
				}
			}
			if Day22(source.String(), 2) != answer(len(active)) {
				t.Fatal("signed cuboids disagree with voxels")
			}
		}
	}
}
