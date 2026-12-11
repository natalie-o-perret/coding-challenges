package day07

import (
	"strconv"
	"strings"
)

func Solve(s string, p int) string {
	path := []string{}
	dirs := map[string]int{"": 0}
	files := map[string]int{}
	for _, l := range strings.Split(strings.TrimSpace(s), "\n") {
		w := strings.Fields(l)
		if len(w) < 2 {
			panic("listing")
		}
		if w[0] == "$" {
			if w[1] == "cd" {
				switch w[2] {
				case "/":
					path = nil
				case "..":
					if len(path) == 0 {
						panic("root parent")
					}
					path = path[:len(path)-1]
				default:
					path = append(path, w[2])
				}
				dirs[strings.Join(path, "/")] = 0
			} else if w[1] != "ls" {
				panic("command")
			}
		} else if w[0] == "dir" {
			dirs[strings.Join(append(append([]string{}, path...), w[1]), "/")] = 0
		} else {
			n, e := strconv.Atoi(w[0])
			if e != nil || n < 0 {
				panic("size")
			}
			files[strings.Join(append(append([]string{}, path...), w[1]), "/")] = n
		}
	}
	for file, n := range files {
		parts := strings.Split(file, "/")
		for i := 0; i < len(parts); i++ {
			dirs[strings.Join(parts[:i], "/")] += n
		}
	}
	total := 0
	if p == 1 {
		for _, n := range dirs {
			if n <= 100000 {
				total += n
			}
		}
	} else {
		need := max(0, dirs[""]-40000000)
		total = dirs[""]
		for _, n := range dirs {
			if n >= need {
				total = min(total, n)
			}
		}
	}
	return strconv.Itoa(total)
}
