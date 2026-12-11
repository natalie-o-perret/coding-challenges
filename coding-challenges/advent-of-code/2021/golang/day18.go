package aoc2021

type snailCell struct{ value, depth int }

func snailParse(source string) []snailCell {
	cursor := 0
	result := []snailCell{}
	var parse func(int)
	parse = func(depth int) {
		require(cursor < len(source), "truncated snailfish number")
		if source[cursor] == '[' {
			cursor++
			parse(depth + 1)
			require(cursor < len(source) && source[cursor] == ',', "missing pair comma")
			cursor++
			parse(depth + 1)
			require(cursor < len(source) && source[cursor] == ']', "missing pair end")
			cursor++
		} else {
			start := cursor
			for cursor < len(source) && source[cursor] >= '0' && source[cursor] <= '9' {
				cursor++
			}
			require(cursor > start, "invalid snailfish leaf")
			result = append(result, snailCell{number(source[start:cursor]), depth})
		}
	}
	require(len(source) > 0 && source[0] == '[', "snailfish root must be a pair")
	parse(0)
	require(cursor == len(source), "trailing snailfish data")
	return result
}

func snailAdd(left, right []snailCell) []snailCell {
	values := append(append([]snailCell{}, left...), right...)
	for i := range values {
		values[i].depth++
	}
	for {
		changed := false
		for i := 0; i+1 < len(values); i++ {
			a, b := values[i], values[i+1]
			if a.depth > 4 && a.depth == b.depth {
				if i > 0 {
					values[i-1].value = plus(values[i-1].value, a.value)
				}
				if i+2 < len(values) {
					values[i+2].value = plus(values[i+2].value, b.value)
				}
				values[i] = snailCell{0, a.depth - 1}
				copy(values[i+1:], values[i+2:])
				values = values[:len(values)-1]
				changed = true
				break
			}
		}
		if changed {
			continue
		}
		for i, cell := range values {
			if cell.value >= 10 {
				left, right := snailCell{cell.value / 2, cell.depth + 1}, snailCell{cell.value/2 + cell.value%2, cell.depth + 1}
				values = append(values, snailCell{})
				copy(values[i+2:], values[i+1:])
				values[i], values[i+1] = left, right
				changed = true
				break
			}
		}
		if !changed {
			return values
		}
	}
}

func snailMagnitude(values []snailCell) int {
	stack := []snailCell{}
	for _, cell := range values {
		stack = append(stack, cell)
		for len(stack) >= 2 && stack[len(stack)-1].depth == stack[len(stack)-2].depth {
			n := len(stack)
			a, b := stack[n-2], stack[n-1]
			stack = stack[:n-2]
			stack = append(stack, snailCell{plus(times(3, a.value), times(2, b.value)), a.depth - 1})
		}
	}
	require(len(stack) == 1 && stack[0].depth == 0, "invalid flat snailfish tree")
	return stack[0].value
}

func Day18(source string, part int) string {
	numbers := [][]snailCell{}
	for _, line := range lines(source) {
		numbers = append(numbers, snailParse(line))
	}
	require(len(numbers) > 0, "missing snailfish numbers")
	if part == 1 {
		sum := numbers[0]
		for _, value := range numbers[1:] {
			sum = snailAdd(sum, value)
		}
		return answer(snailMagnitude(sum))
	}
	require(len(numbers) > 1, "need two snailfish numbers")
	best := 0
	for i, left := range numbers {
		for j, right := range numbers {
			if i != j {
				best = max(best, snailMagnitude(snailAdd(left, right)))
			}
		}
	}
	return answer(best)
}
