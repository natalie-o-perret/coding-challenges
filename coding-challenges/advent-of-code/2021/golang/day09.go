package aoc2021

import "slices"

func Day09(source string, part int) string {
	rows := grid(source, "0123456789")
	height, width := len(rows), len(rows[0])
	lows := map[point]bool{}
	risk := 0
	for y, row := range rows {
		for x := range row {
			p := point{x, y}
			low := true
			for _, q := range neighbours(p, width, height) {
				if rows[q.y][q.x] <= rows[y][x] {
					low = false
				}
			}
			if low {
				lows[p] = true
				risk += int(rows[y][x]-'0') + 1
			}
		}
	}
	if part == 1 {
		return answer(risk)
	}
	owners, counts := map[point]point{}, map[point]int{}
	for level := byte('0'); level <= '8'; level++ {
		for y, row := range rows {
			for x := range row {
				if row[x] != level {
					continue
				}
				p, target := point{x, y}, point{x, y}
				found := lows[p]
				if !found {
					for _, q := range neighbours(p, width, height) {
						if rows[q.y][q.x] < level {
							owner, ok := owners[q]
							require(ok, "missing downhill basin")
							require(!found || target == owner, "location drains to multiple low points")
							target, found = owner, true
						}
					}
				}
				require(found, "location cannot drain to a low point")
				owners[p] = target
				counts[target]++
			}
		}
	}
	sizes := []int{}
	for _, count := range counts {
		sizes = append(sizes, count)
	}
	require(len(sizes) >= 3, "fewer than three basins")
	slices.Sort(sizes)
	n := len(sizes)
	return answer(times(times(sizes[n-1], sizes[n-2]), sizes[n-3]))
}
