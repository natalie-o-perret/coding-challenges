package solver

import (
	"math/big"
	"math/bits"
	"regexp"
	"strconv"
	"strings"
)

type cube struct{ fixed, value uint64 }
type write struct {
	c     cube
	value uint64
}

func Solve(source string, part int) string {
	pattern := regexp.MustCompile(`^mem\[([0-9]+)\] = ([0-9]+)$`)
	mask := ""
	memory := map[uint64]uint64{}
	writes := []write{}
	for _, line := range strings.Split(strings.ReplaceAll(strings.TrimSpace(source), "\r\n", "\n"), "\n") {
		if strings.HasPrefix(line, "mask = ") {
			mask = line[7:]
			if len(mask) != 36 {
				panic("Invalid mask")
			}
			for _, c := range mask {
				if c != 'X' && c != '0' && c != '1' {
					panic("Invalid mask")
				}
			}
			continue
		}
		m := pattern.FindStringSubmatch(line)
		if m == nil || mask == "" {
			panic("Invalid write")
		}
		address, e := strconv.ParseUint(m[1], 10, 36)
		if e != nil {
			panic(e)
		}
		value, e := strconv.ParseUint(m[2], 10, 36)
		if e != nil {
			panic(e)
		}
		var ones, fixed, keep uint64
		for _, c := range mask {
			ones <<= 1
			fixed <<= 1
			keep <<= 1
			if c == '1' {
				ones++
			}
			if c != 'X' {
				fixed++
			}
			if c != '0' {
				keep++
			}
		}
		if part == 1 {
			memory[address] = (value & keep) | ones
		} else {
			writes = append(writes, write{cube{fixed, (address | ones) & fixed}, value})
		}
	}
	if mask == "" {
		panic("Missing mask")
	}
	total := big.NewInt(0)
	if part == 1 {
		for _, v := range memory {
			total.Add(total, new(big.Int).SetUint64(v))
		}
		return total.String()
	}
	covered := map[cube]*big.Int{}
	for i := len(writes) - 1; i >= 0; i-- {
		w := writes[i]
		size := new(big.Int).Lsh(big.NewInt(1), uint(36-bits.OnesCount64(w.c.fixed)))
		updates := map[cube]*big.Int{w.c: big.NewInt(1)}
		for c, sign := range covered {
			if (w.c.value^c.value)&w.c.fixed&c.fixed != 0 {
				continue
			}
			intersection := cube{w.c.fixed | c.fixed, w.c.value | c.value}
			volume := new(big.Int).Lsh(big.NewInt(1), uint(36-bits.OnesCount64(intersection.fixed)))
			size.Sub(size, new(big.Int).Mul(sign, volume))
			if updates[intersection] == nil {
				updates[intersection] = big.NewInt(0)
			}
			updates[intersection].Sub(updates[intersection], sign)
		}
		total.Add(total, new(big.Int).Mul(new(big.Int).SetUint64(w.value), size))
		for c, sign := range updates {
			if covered[c] == nil {
				covered[c] = big.NewInt(0)
			}
			covered[c].Add(covered[c], sign)
			if covered[c].Sign() == 0 {
				delete(covered, c)
			}
		}
	}
	return total.String()
}
func Check() {
	if Solve("mask = XXXXXXXXXXXXXXXXXXXXXXXXXXXXX1XXXX0X\nmem[8] = 11\nmem[7] = 101\nmem[8] = 0", 1) != "165" || Solve("mask = 000000000000000000000000000000X1001X\nmem[42] = 100\nmask = 00000000000000000000000000000000X0XX\nmem[26] = 1", 2) != "208" || Solve("mask = XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX\nmem[0] = 2", 2) != "137438953472" {
		panic("Assertion failed")
	}
}
