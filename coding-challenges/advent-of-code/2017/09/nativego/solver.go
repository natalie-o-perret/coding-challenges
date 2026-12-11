package day09

import "strings"

func Solve(source string, part int) int64 {
	depth, score, garbage := int64(0), int64(0), int64(0)
	inside, cancel := false, false
	for _, c := range strings.TrimSpace(source) {
		if cancel {
			cancel = false
		} else if inside {
			if c == '!' {
				cancel = true
			} else if c == '>' {
				inside = false
			} else {
				garbage++
			}
		} else {
			switch c {
			case '<':
				inside = true
			case '{':
				depth++
				score += depth
			case '}':
				depth--
				if depth < 0 {
					panic("unbalanced group")
				}
			case ',':
			default:
				panic("invalid stream")
			}
		}
	}
	if depth != 0 || inside || cancel {
		panic("incomplete stream")
	}
	if part == 1 {
		return score
	}
	return garbage
}
