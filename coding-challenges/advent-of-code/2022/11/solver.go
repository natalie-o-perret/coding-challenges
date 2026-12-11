package day11

import (
	"math/big"
	"regexp"
	"sort"
	"strconv"
	"strings"
)

type monkey struct {
	items       []*big.Int
	op, operand string
	div         *big.Int
	yes, no     int
}

func Business(s string, rounds int, relief bool) string {
	ms := []monkey{}
	digits := regexp.MustCompile(`\d+`)
	operation := regexp.MustCompile(`^Operation: new = old ([+*]) (old|\d+)$`)
	mod := big.NewInt(1)
	for _, block := range strings.Split(strings.TrimSpace(s), "\n\n") {
		lines := strings.Split(block, "\n")
		if len(lines) != 6 {
			panic("monkey")
		}
		m := monkey{}
		for _, v := range digits.FindAllString(lines[1], -1) {
			n, ok := new(big.Int).SetString(v, 10)
			if !ok {
				panic("item")
			}
			m.items = append(m.items, n)
		}
		op := operation.FindStringSubmatch(strings.TrimSpace(lines[2]))
		if op == nil {
			panic("operation")
		}
		m.op, m.operand = op[1], op[2]
		nums := []int{}
		for _, l := range lines[3:] {
			n, e := strconv.Atoi(digits.FindString(l))
			if e != nil {
				panic(e)
			}
			nums = append(nums, n)
		}
		if nums[0] <= 0 {
			panic("divisor")
		}
		m.div = big.NewInt(int64(nums[0]))
		m.yes, m.no = nums[1], nums[2]
		mod.Mul(mod, m.div)
		ms = append(ms, m)
	}
	counts := make([]int64, len(ms))
	for r := 0; r < rounds; r++ {
		for i := range ms {
			for len(ms[i].items) > 0 {
				old := ms[i].items[0]
				ms[i].items = ms[i].items[1:]
				arg := old
				if ms[i].operand != "old" {
					var ok bool
					arg, ok = new(big.Int).SetString(ms[i].operand, 10)
					if !ok {
						panic("operand")
					}
				}
				value := new(big.Int)
				if ms[i].op == "+" {
					value.Add(old, arg)
				} else {
					value.Mul(old, arg)
				}
				if relief {
					value.Quo(value, big.NewInt(3))
				} else {
					value.Mod(value, mod)
				}
				target := ms[i].no
				if new(big.Int).Mod(value, ms[i].div).Sign() == 0 {
					target = ms[i].yes
				}
				if target < 0 || target >= len(ms) {
					panic("target")
				}
				ms[target].items = append(ms[target].items, value)
				counts[i]++
			}
		}
	}
	sort.Slice(counts, func(i, j int) bool { return counts[i] < counts[j] })
	return new(big.Int).Mul(big.NewInt(counts[len(counts)-1]), big.NewInt(counts[len(counts)-2])).String()
}
func Solve(s string, p int) string {
	if p == 1 {
		return Business(s, 20, true)
	}
	return Business(s, 10000, false)
}
