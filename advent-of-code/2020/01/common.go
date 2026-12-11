package day01

import (
	"strconv"
	"strings"
)

func Solve(text string, part int) int64 {
	var ns []int64
	for _, s := range strings.Split(strings.TrimSuffix(strings.ReplaceAll(text, "\r\n", "\n"), "\n"), "\n") {
		if s == "" {
			panic("empty expense")
		}
		for _, c := range s {
			if c < '0' || c > '9' {
				panic("invalid expense")
			}
		}
		n, err := strconv.ParseInt(s, 10, 64)
		if err != nil {
			panic(err)
		}
		ns = append(ns, n)
	}
	for i, a := range ns {
		if a > 2020 {
			continue
		}
		for j := i + 1; j < len(ns); j++ {
			b := ns[j]
			if b > 2020 {
				continue
			}
			if part == 1 && a+b == 2020 {
				return a * b
			}
			if part == 2 {
				for k := j + 1; k < len(ns); k++ {
					if ns[k] <= 2020 && a+b+ns[k] == 2020 {
						return a * b * ns[k]
					}
				}
			}
		}
	}
	panic("no expense combination")
}
