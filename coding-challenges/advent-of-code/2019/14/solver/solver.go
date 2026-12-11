package solver

import (
	"math/big"
	"regexp"
	"strings"
)

type ingredient struct {
	name  string
	count *big.Int
}
type reaction struct {
	amount *big.Int
	inputs []ingredient
}

func chemical(s string) ingredient {
	m := regexp.MustCompile(`^\s*([1-9]\d*) ([A-Z]+)\s*$`).FindStringSubmatch(s)
	if m == nil {
		panic("Invalid chemical")
	}
	n, ok := new(big.Int).SetString(m[1], 10)
	if !ok {
		panic("Invalid amount")
	}
	return ingredient{m[2], n}
}
func Parse(text string) map[string]reaction {
	r := map[string]reaction{}
	for _, line := range strings.Split(text, "\n") {
		if strings.TrimSpace(line) == "" {
			continue
		}
		sides := strings.Split(strings.TrimSpace(line), " => ")
		if len(sides) != 2 {
			panic("Invalid reaction")
		}
		out := chemical(sides[1])
		if _, ok := r[out.name]; ok || out.name == "ORE" {
			panic("Duplicate reaction or ORE output")
		}
		var inputs []ingredient
		for _, term := range strings.Split(sides[0], ", ") {
			inputs = append(inputs, chemical(term))
		}
		r[out.name] = reaction{out.count, inputs}
	}
	done := map[string]bool{}
	active := map[string]bool{}
	var visit func(string)
	visit = func(name string) {
		if name == "ORE" || done[name] {
			return
		}
		rx, ok := r[name]
		if !ok || active[name] {
			panic("Cyclic or missing reaction")
		}
		active[name] = true
		for _, i := range rx.inputs {
			visit(i.name)
		}
		delete(active, name)
		done[name] = true
	}
	visit("FUEL")
	return r
}
func Ore(r map[string]reaction, fuel *big.Int) *big.Int {
	if fuel.Sign() < 0 {
		panic("Negative fuel")
	}
	surplus := map[string]*big.Int{}
	var need func(string, *big.Int) *big.Int
	need = func(name string, amount *big.Int) *big.Int {
		if name == "ORE" {
			return new(big.Int).Set(amount)
		}
		available := surplus[name]
		if available == nil {
			available = new(big.Int)
		}
		used := new(big.Int).Set(amount)
		if used.Cmp(available) > 0 {
			used.Set(available)
		}
		amount = new(big.Int).Sub(amount, used)
		rx := r[name]
		batches := new(big.Int).Sub(rx.amount, big.NewInt(1))
		batches.Add(batches, amount).Div(batches, rx.amount)
		left := new(big.Int).Mul(batches, rx.amount)
		left.Sub(left, amount).Add(left, new(big.Int).Sub(available, used))
		surplus[name] = left
		total := new(big.Int)
		for _, i := range rx.inputs {
			total.Add(total, need(i.name, new(big.Int).Mul(i.count, batches)))
		}
		return total
	}
	return need("FUEL", fuel)
}
func MaximumFuel(r map[string]reaction, budget *big.Int) *big.Int {
	if budget.Sign() < 0 {
		panic("Negative budget")
	}
	low, high := new(big.Int), big.NewInt(1)
	one := big.NewInt(1)
	for Ore(r, high).Cmp(budget) <= 0 {
		high.Mul(high, big.NewInt(2))
	}
	for new(big.Int).Add(low, one).Cmp(high) < 0 {
		mid := new(big.Int).Add(low, high)
		mid.Div(mid, big.NewInt(2))
		if Ore(r, mid).Cmp(budget) <= 0 {
			low = mid
		} else {
			high = mid
		}
	}
	return low
}
func Solve(text string, part int) string {
	r := Parse(text)
	if part == 1 {
		return Ore(r, big.NewInt(1)).String()
	}
	return MaximumFuel(r, big.NewInt(1000000000000)).String()
}
func SelfTest() {
	r := Parse("10 ORE => 10 A\n1 ORE => 1 B\n7 A, 1 B => 1 C\n7 A, 1 C => 1 D\n7 A, 1 D => 1 E\n7 A, 1 E => 1 FUEL")
	s := Parse("3 ORE => 2 A\n3 A => 1 FUEL")
	if Ore(r, big.NewInt(1)).String() != "31" || Ore(r, big.NewInt(2)).String() != "62" || Ore(s, big.NewInt(2)).String() != "9" || MaximumFuel(s, big.NewInt(9)).String() != "2" || MaximumFuel(s, big.NewInt(0)).Sign() != 0 {
		panic("Reaction assertion failed")
	}
}
