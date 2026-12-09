package puzzle

import (
	"strconv"
	"strings"
)

func Decode(text string, width, height, part int) string {
	text = strings.TrimSpace(text)
	size := width * height
	if len(text) == 0 || len(text)%size != 0 {
		panic("invalid image")
	}
	for _, c := range text {
		if c < '0' || c > '9' {
			panic("invalid image")
		}
	}
	count := func(layer string, c byte) int { return strings.Count(layer, string(c)) }
	if part == 1 {
		best := text[:size]
		for i := size; i < len(text); i += size {
			layer := text[i : i+size]
			if count(layer, '0') < count(best, '0') {
				best = layer
			}
		}
		return strconv.Itoa(count(best, '1') * count(best, '2'))
	}
	rows := make([]string, height)
	for y := 0; y < height; y++ {
		row := make([]byte, width)
		for x := 0; x < width; x++ {
			pixel := byte('2')
			for i := y*width + x; i < len(text); i += size {
				if text[i] != '2' {
					pixel = text[i]
					break
				}
			}
			switch pixel {
			case '1':
				row[x] = '#'
			case '0', '2':
				row[x] = ' '
			default:
				panic("invalid visible pixel")
			}
		}
		rows[y] = string(row)
	}
	return strings.Join(rows, "\n")
}
func Solve(text string, part int) string { return Decode(text, 25, 6, part) }
func Check() bool {
	return Decode("123456789012", 3, 2, 1) == "1" && Decode("0222112222120000", 2, 2, 2) == " #\n# "
}
