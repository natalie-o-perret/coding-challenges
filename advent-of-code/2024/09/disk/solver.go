package disk

import "strings"

func Solve(source string, whole bool) int64 {
	text := strings.TrimSpace(source)
	if text == "" {
		panic("Empty disk map")
	}
	disk := []int{}
	sizes := []int{}
	for i, c := range text {
		if c < '0' || c > '9' {
			panic("Invalid disk map")
		}
		n := int(c - '0')
		sizes = append(sizes, n)
		id := -1
		if i%2 == 0 {
			id = i / 2
		}
		for j := 0; j < n; j++ {
			disk = append(disk, id)
		}
	}
	if whole {
		for id := (len(sizes) - 1) / 2; id >= 0; id-- {
			n := sizes[2*id]
			if n == 0 {
				continue
			}
			start := 0
			for disk[start] != id {
				start++
			}
			for p := 0; p < start; {
				if disk[p] != -1 {
					p++
					continue
				}
				end := p
				for end < start && disk[end] == -1 {
					end++
				}
				if end-p >= n {
					for j := 0; j < n; j++ {
						disk[p+j] = id
						disk[start+j] = -1
					}
					break
				}
				p = end
			}
		}
	} else {
		for l, r := 0, len(disk)-1; l < r; {
			if disk[l] >= 0 {
				l++
			} else if disk[r] < 0 {
				r--
			} else {
				disk[l] = disk[r]
				disk[r] = -1
			}
		}
	}
	var total int64
	for i, id := range disk {
		if id >= 0 {
			total += int64(i) * int64(id)
		}
	}
	return total
}
