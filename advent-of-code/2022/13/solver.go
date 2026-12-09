package day13

import (
	"encoding/json"
	"sort"
	"strconv"
	"strings"
)

func compare(a, b any) int {
	an, ai := a.(json.Number)
	bn, bi := b.(json.Number)
	if ai && bi {
		av, ae := an.Int64()
		bv, be := bn.Int64()
		if ae != nil || be != nil {
			panic("packet integer outside int64")
		}
		if av < bv {
			return -1
		}
		if av > bv {
			return 1
		}
		return 0
	}
	var aa, bb []any
	if ai {
		aa = []any{a}
	} else {
		var ok bool
		aa, ok = a.([]any)
		if !ok {
			panic("packet")
		}
	}
	if bi {
		bb = []any{b}
	} else {
		var ok bool
		bb, ok = b.([]any)
		if !ok {
			panic("packet")
		}
	}
	for i := 0; i < min(len(aa), len(bb)); i++ {
		if c := compare(aa[i], bb[i]); c != 0 {
			return c
		}
	}
	if len(aa) < len(bb) {
		return -1
	}
	if len(aa) > len(bb) {
		return 1
	}
	return 0
}
func Solve(s string, p int) string {
	type packet struct {
		v   any
		tag int
	}
	packets := []packet{}
	for _, l := range strings.Split(strings.TrimSpace(s), "\n") {
		if l == "" {
			continue
		}
		var v any
		decoder := json.NewDecoder(strings.NewReader(l))
		decoder.UseNumber()
		if e := decoder.Decode(&v); e != nil {
			panic(e)
		}
		packets = append(packets, packet{v, 0})
	}
	if len(packets)%2 != 0 {
		panic("pairs")
	}
	if p == 1 {
		total := 0
		for i := 0; i < len(packets); i += 2 {
			if compare(packets[i].v, packets[i+1].v) < 0 {
				total += i/2 + 1
			}
		}
		return strconv.Itoa(total)
	}
	packets = append(packets, packet{[]any{[]any{json.Number("2")}}, 1}, packet{[]any{[]any{json.Number("6")}}, 2})
	sort.SliceStable(packets, func(i, j int) bool { return compare(packets[i].v, packets[j].v) < 0 })
	product := 1
	for i, v := range packets {
		if v.tag != 0 {
			product *= i + 1
		}
	}
	return strconv.Itoa(product)
}
