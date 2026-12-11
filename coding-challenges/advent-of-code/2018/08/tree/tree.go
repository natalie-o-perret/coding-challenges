package tree

import (
	"fmt"
	"math"
	"strconv"
	"strings"
)

type frame struct {
	children, metadata uint64
	values             []uint64
}

func Solve(source string) (uint64, uint64, error) {
	data := []uint64{}
	for _, token := range strings.Fields(source) {
		for _, c := range token {
			if c < '0' || c > '9' {
				return 0, 0, fmt.Errorf("invalid integer")
			}
		}
		n, err := strconv.ParseUint(token, 10, 64)
		if err != nil {
			return 0, 0, err
		}
		data = append(data, n)
	}
	index := 0
	header := func() (frame, error) {
		if len(data)-index < 2 {
			return frame{}, fmt.Errorf("truncated header")
		}
		f := frame{children: data[index], metadata: data[index+1]}
		index += 2
		return f, nil
	}
	root, err := header()
	if err != nil {
		return 0, 0, err
	}
	stack := []frame{root}
	var total, value uint64
	for len(stack) > 0 {
		f := &stack[len(stack)-1]
		if f.children > 0 {
			f.children--
			child, err := header()
			if err != nil {
				return 0, 0, err
			}
			stack = append(stack, child)
			continue
		}
		if f.metadata > uint64(len(data)-index) {
			return 0, 0, fmt.Errorf("truncated metadata")
		}
		value = 0
		for _, n := range data[index : index+int(f.metadata)] {
			if total > math.MaxUint64-n {
				return 0, 0, fmt.Errorf("sum overflow")
			}
			total += n
			var add uint64
			if len(f.values) == 0 {
				add = n
			} else if n > 0 && n <= uint64(len(f.values)) {
				add = f.values[n-1]
			}
			if value > math.MaxUint64-add {
				return 0, 0, fmt.Errorf("value overflow")
			}
			value += add
		}
		index += int(f.metadata)
		stack = stack[:len(stack)-1]
		if len(stack) > 0 {
			parent := &stack[len(stack)-1]
			parent.values = append(parent.values, value)
		}
	}
	if index != len(data) {
		return 0, 0, fmt.Errorf("trailing data")
	}
	return total, value, nil
}
func Checks() {
	a, b, err := Solve("2 3 0 3 10 11 12 1 1 0 1 99 2 1 1 2")
	if err != nil || a != 138 || b != 66 {
		panic("sample")
	}
	a, b, err = Solve("1 3 0 1 7 0 1 2")
	if err != nil || a != 10 || b != 7 {
		panic("references")
	}
	for _, s := range []string{"", "0", "0 1", "0 0 1", "-1 0", "0 -1"} {
		if _, _, err := Solve(s); err == nil {
			panic("malformed tree accepted")
		}
	}
}
