package main

import (
	"fmt"
	"os"
	"sort"
	"strconv"
	"strings"
)

func number(s string) int {
	n, e := strconv.Atoi(s)
	if e != nil || n < 0 {
		panic("invalid number")
	}
	return n
}
func abs(n int) int {
	if n < 0 {
		return -n
	}
	return n
}
func solve(s string, part int) string {

	rows := [][3]int{}
	for _, line := range strings.Split(strings.TrimSpace(s), "\n") {
		f := strings.Fields(line)
		if len(f) != 3 {
			panic("invalid row")
		}
		rows = append(rows, [3]int{number(f[0]), number(f[1]), number(f[2])})
	}
	if part == 2 {
		if len(rows)%3 != 0 {
			panic("incomplete group")
		}
		r := [][3]int{}
		for i := 0; i < len(rows); i += 3 {
			for j := 0; j < 3; j++ {
				r = append(r, [3]int{rows[i][j], rows[i+1][j], rows[i+2][j]})
			}
		}
		rows = r
	}
	count := 0
	for _, r := range rows {
		a := []int{r[0], r[1], r[2]}
		sort.Ints(a)
		if a[0] <= 0 {
			panic("invalid side")
		}
		if a[0] > a[2]-a[1] {
			count++
		}
	}
	return strconv.Itoa(count)

}

func main() {
	expected := []string{"3", "6"}
	if solve("101 301 501\n102 302 502\n103 303 503\n201 401 601\n202 402 602\n203 403 603", 1) != expected[1-1] {
		panic("sample")
	}
	b, e := os.ReadFile("../input.txt")
	if e != nil {
		panic(e)
	}
	fmt.Println("Go: " + solve(string(b), 1))
}
