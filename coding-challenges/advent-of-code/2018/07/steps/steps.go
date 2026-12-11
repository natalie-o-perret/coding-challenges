package steps

import (
	"fmt"
	"math"
	"strings"
)

func Solve(source string, workers int, base uint64) (string, uint64, error) {
	if workers < 1 {
		return "", 0, fmt.Errorf("no workers")
	}
	var exists, done [26]bool
	var deps [26]uint32
	var active [26]bool
	var ends [26]uint64
	count := 0
	for _, line := range strings.Split(strings.TrimSuffix(strings.ReplaceAll(source, "\r\n", "\n"), "\n"), "\n") {
		if source == "" {
			break
		}
		if len(line) != 48 || line[5] < 'A' || line[5] > 'Z' || line[36] < 'A' || line[36] > 'Z' || line != fmt.Sprintf("Step %c must be finished before step %c can begin.", line[5], line[36]) {
			return "", 0, fmt.Errorf("invalid dependency")
		}
		a, b := int(line[5]-'A'), int(line[36]-'A')
		for _, n := range []int{a, b} {
			if !exists[n] {
				exists[n] = true
				count++
			}
		}
		deps[b] |= 1 << a
	}
	var mask uint32
	var time uint64
	order := ""
	completed, running := 0, 0
	for completed < count {
		for n := 0; n < 26; n++ {
			if exists[n] && !done[n] && !active[n] && deps[n] & ^mask == 0 && running < workers {
				duration := uint64(n + 1)
				if base > math.MaxUint64-duration || time > math.MaxUint64-base-duration {
					return "", 0, fmt.Errorf("time overflow")
				}
				active[n] = true
				ends[n] = time + base + duration
				running++
			}
		}
		if running == 0 {
			return "", 0, fmt.Errorf("dependency cycle")
		}
		next := uint64(math.MaxUint64)
		for n := range 26 {
			if active[n] && ends[n] < next {
				next = ends[n]
			}
		}
		time = next
		for n := range 26 {
			if active[n] && ends[n] == time {
				active[n] = false
				done[n] = true
				mask |= 1 << n
				running--
				completed++
				order += string(rune('A' + n))
			}
		}
	}
	return order, time, nil
}

func Checks() {
	lines := []string{}
	for _, pair := range []string{"CA", "CF", "AB", "AD", "BE", "DE", "FE"} {
		lines = append(lines, fmt.Sprintf("Step %c must be finished before step %c can begin.", pair[0], pair[1]))
	}
	sample := strings.Join(lines, "\n")
	order, _, err := Solve(sample, 1, 0)
	if err != nil || order != "CABDFE" {
		panic("order test")
	}
	_, time, err := Solve(sample, 2, 0)
	if err != nil || time != 15 {
		panic("schedule test")
	}
	simultaneous := "Step A must be finished before step D can begin.\nStep B must be finished before step C can begin.\nStep D must be finished before step E can begin.\nStep C must be finished before step E can begin."
	_, time, err = Solve(simultaneous, 2, 0)
	if err != nil || time != 10 {
		panic("simultaneous completion test")
	}
	if _, _, err = Solve("Step A must be finished before step A can begin.", 1, 0); err == nil {
		panic("cycle accepted")
	}
}
