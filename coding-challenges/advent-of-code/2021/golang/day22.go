package aoc2021

import (
	"math/big"
	"regexp"
)

type cuboid [6]int

func intersect(a, b cuboid) (cuboid, bool) {
	result := cuboid{}
	for i := 0; i < 6; i += 2 {
		result[i] = max(a[i], b[i])
		result[i+1] = min(a[i+1], b[i+1])
		if result[i] > result[i+1] {
			return result, false
		}
	}
	return result, true
}

func Day22(source string, part int) string {
	pattern := regexp.MustCompile(`^(on|off) x=(-?\d+)\.\.(-?\d+),y=(-?\d+)\.\.(-?\d+),z=(-?\d+)\.\.(-?\d+)$`)
	boxes := map[cuboid]int{}
	for _, line := range lines(source) {
		fields := pattern.FindStringSubmatch(line)
		require(fields != nil, "invalid reboot instruction")
		box := cuboid{}
		for i := range box {
			box[i] = number(fields[i+2])
		}
		for i := 0; i < 6; i += 2 {
			require(box[i] <= box[i+1], "reversed cuboid bounds")
		}
		if part == 1 {
			var ok bool
			box, ok = intersect(box, cuboid{-50, 50, -50, 50, -50, 50})
			if !ok {
				continue
			}
		}
		updates := map[cuboid]int{}
		for previous, coefficient := range boxes {
			if overlap, ok := intersect(previous, box); ok {
				updates[overlap] = minus(updates[overlap], coefficient)
			}
		}
		if fields[1] == "on" {
			updates[box] = plus(updates[box], 1)
		}
		for current, coefficient := range updates {
			boxes[current] = plus(boxes[current], coefficient)
			if boxes[current] == 0 {
				delete(boxes, current)
			}
		}
	}
	total := new(big.Int)
	for box, coefficient := range boxes {
		volume := big.NewInt(int64(coefficient))
		for i := 0; i < 6; i += 2 {
			length := new(big.Int).Sub(big.NewInt(int64(box[i+1])), big.NewInt(int64(box[i])))
			length.Add(length, big.NewInt(1))
			volume.Mul(volume, length)
		}
		total.Add(total, volume)
	}
	return total.String()
}
