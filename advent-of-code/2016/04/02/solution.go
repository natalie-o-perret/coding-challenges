package main

import (
	"fmt"
	"os"
	"regexp"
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

	total, found := 0, -1
	pattern := regexp.MustCompile(`^([a-z-]+)-([0-9]+)\[([a-z]{5})\]$`)
	for _, line := range strings.Split(strings.TrimSpace(s), "\n") {
		m := pattern.FindStringSubmatch(line)
		if m == nil {
			panic("invalid room")
		}
		name, id := m[1], number(m[2])
		counts := map[byte]int{}
		for i := range name {
			if name[i] != '-' {
				counts[name[i]]++
			}
		}
		letters := []byte{}
		for c := range counts {
			letters = append(letters, c)
		}
		sort.Slice(letters, func(i, j int) bool {
			a, b := letters[i], letters[j]
			return counts[a] > counts[b] || counts[a] == counts[b] && a < b
		})
		if len(letters) < 5 || string(letters[:5]) != m[3] {
			continue
		}
		total += id
		decoded := []byte(name)
		for i, c := range decoded {
			if c == '-' {
				decoded[i] = ' '
			} else {
				decoded[i] = byte((int(c-'a')+id)%26) + 'a'
			}
		}
		if string(decoded) == "northpole object storage" {
			found = id
		}
	}
	if part == 2 {
		if found < 0 {
			panic("northpole room missing")
		}
		return strconv.Itoa(found)
	}
	return strconv.Itoa(total)

}

func main() {
	expected := []string{"1515", "1"}
	if solve("aaaaa-bbb-z-y-x-123[abxyz]\na-b-c-d-e-f-g-h-987[abcde]\nnot-a-real-room-404[oarel]\ntotally-real-room-200[decoy]\nmnqsgonkd-naidbs-rsnqzfd-1[ndsqa]", 2) != expected[2-1] {
		panic("sample")
	}
	b, e := os.ReadFile("../input.txt")
	if e != nil {
		panic(e)
	}
	fmt.Println("Go: " + solve(string(b), 2))
}
