package aoc2021

import (
	"regexp"
)

type rotation3 struct {
	permutation [3]int
	signs       [3]int
}

func properRotations() []rotation3 {
	result := []rotation3{}
	for _, p := range [][3]int{{0, 1, 2}, {0, 2, 1}, {1, 0, 2}, {1, 2, 0}, {2, 0, 1}, {2, 1, 0}} {
		parity := 1
		for i := 0; i < 3; i++ {
			for j := i + 1; j < 3; j++ {
				if p[i] > p[j] {
					parity = -parity
				}
			}
		}
		for _, x := range []int{-1, 1} {
			for _, y := range []int{-1, 1} {
				for _, z := range []int{-1, 1} {
					if parity*x*y*z == 1 {
						result = append(result, rotation3{p, [3]int{x, y, z}})
					}
				}
			}
		}
	}
	return result
}

func rotated(p point3, r rotation3) point3 {
	values := [3]int{p.x, p.y, p.z}
	return point3{times(r.signs[0], values[r.permutation[0]]), times(r.signs[1], values[r.permutation[1]]), times(r.signs[2], values[r.permutation[2]])}
}
func translated(p, q point3) point3 { return point3{plus(p.x, q.x), plus(p.y, q.y), plus(p.z, q.z)} }
func difference3(p, q point3) point3 {
	return point3{minus(p.x, q.x), minus(p.y, q.y), minus(p.z, q.z)}
}

func Day19(source string, part int) string {
	scanners := [][]point3{}
	identifiers := map[string]bool{}
	header := regexp.MustCompile(`^--- scanner (\d+) ---$`)
	beacon := regexp.MustCompile(`^-?\d+,-?\d+,-?\d+$`)
	for _, line := range lines(source) {
		if fields := header.FindStringSubmatch(line); fields != nil {
			require(!identifiers[fields[1]], "duplicate scanner")
			identifiers[fields[1]] = true
			scanners = append(scanners, nil)
		} else {
			require(len(scanners) > 0 && beacon.MatchString(line), "invalid beacon")
			values := csv(line)
			p := point3{values[0], values[1], values[2]}
			for _, previous := range scanners[len(scanners)-1] {
				require(previous != p, "duplicate beacon")
			}
			scanners[len(scanners)-1] = append(scanners[len(scanners)-1], p)
		}
	}
	require(len(scanners) > 0, "missing scanners")
	for _, scanner := range scanners {
		require(len(scanner) > 0, "empty scanner")
	}
	known := map[point3]bool{}
	for _, p := range scanners[0] {
		known[p] = true
	}
	positions := []point3{{0, 0, 0}}
	pending := scanners[1:]
	rotations := properRotations()
	for len(pending) > 0 {
		next := [][]point3{}
		progress := false
		for _, scanner := range pending {
			found := false
			for _, rotation := range rotations {
				points := []point3{}
				for _, p := range scanner {
					points = append(points, rotated(p, rotation))
				}
				translations := map[point3]int{}
				for a := range known {
					for _, b := range points {
						offset := difference3(a, b)
						translations[offset]++
					}
				}
				for offset, count := range translations {
					if count < 12 {
						continue
					}
					overlap := 0
					for _, p := range points {
						if known[translated(p, offset)] {
							overlap++
						}
					}
					if overlap >= 12 {
						for _, p := range points {
							known[translated(p, offset)] = true
						}
						positions = append(positions, offset)
						found = true
						progress = true
						break
					}
				}
				if found {
					break
				}
			}
			if !found {
				next = append(next, scanner)
			}
		}
		require(progress, "scanners cannot be aligned with twelve overlapping beacons")
		pending = next
	}
	if part == 1 {
		return answer(len(known))
	}
	distance := 0
	for _, a := range positions {
		for _, b := range positions {
			d := difference3(a, b)
			distance = max(distance, plus(plus(abs(d.x), abs(d.y)), abs(d.z)))
		}
	}
	return answer(distance)
}
