package day21

import (
	"math/big"
	"strings"
)

func apply(a, b *big.Rat, op string) *big.Rat {
	r := new(big.Rat)
	switch op {
	case "+":
		return r.Add(a, b)
	case "-":
		return r.Sub(a, b)
	case "*":
		return r.Mul(a, b)
	case "/":
		return r.Quo(a, b)
	}
	panic("operator")
}
func Solve(s string, p int) string {
	expressions := map[string][]string{}
	for _, l := range strings.Split(strings.TrimSpace(s), "\n") {
		pair := strings.SplitN(l, ": ", 2)
		if len(pair) != 2 {
			panic("expression")
		}
		w := strings.Fields(pair[1])
		if len(w) != 1 && len(w) != 3 {
			panic("expression")
		}
		expressions[pair[0]] = w
	}
	var value func(string, *big.Rat) *big.Rat
	value = func(name string, human *big.Rat) *big.Rat {
		if name == "humn" && human != nil {
			return new(big.Rat).Set(human)
		}
		w, ok := expressions[name]
		if !ok {
			panic("unknown name")
		}
		if len(w) == 1 {
			v, ok := new(big.Rat).SetString(w[0])
			if !ok {
				panic("number")
			}
			return v
		}
		return apply(value(w[0], human), value(w[2], human), w[1])
	}
	var depends func(string) bool
	depends = func(name string) bool {
		w := expressions[name]
		return name == "humn" || len(w) == 3 && (depends(w[0]) || depends(w[2]))
	}
	var answer *big.Rat
	if p == 1 {
		answer = value("root", nil)
	} else {
		root := expressions["root"]
		if len(root) != 3 {
			panic("root")
		}
		a, b := root[0], root[2]
		if depends(a) == depends(b) {
			panic("root needs one unknown branch")
		}
		node, target := a, value(b, nil)
		if !depends(a) {
			node, target = b, value(a, nil)
		}
		for node != "humn" {
			w := expressions[node]
			if len(w) != 3 || depends(w[0]) == depends(w[2]) {
				panic("non-invertible expression")
			}
			if depends(w[0]) {
				known := value(w[2], nil)
				switch w[1] {
				case "+":
					target = apply(target, known, "-")
				case "-":
					target = apply(target, known, "+")
				case "*":
					target = apply(target, known, "/")
				case "/":
					target = apply(target, known, "*")
				default:
					panic("operator")
				}
				node = w[0]
			} else {
				known := value(w[0], nil)
				switch w[1] {
				case "+":
					target = apply(target, known, "-")
				case "-":
					target = apply(known, target, "-")
				case "*":
					target = apply(target, known, "/")
				case "/":
					target = apply(known, target, "/")
				default:
					panic("operator")
				}
				node = w[2]
			}
		}
		answer = target
		if value(a, answer).Cmp(value(b, answer)) != 0 {
			panic("invalid candidate")
		}
	}
	if !answer.IsInt() {
		panic("non-integral answer")
	}
	return answer.Num().String()
}
