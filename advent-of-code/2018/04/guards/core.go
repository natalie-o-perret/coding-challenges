package guards

import (
	"sort"
	"strconv"
	"strings"
	"time"
)

const Sample = "[1518-11-03 00:09] wakes up\n[1518-11-01 00:00] Guard #10 begins shift\n[1518-11-01 00:05] falls asleep\n[1518-11-01 00:07] wakes up\n[1518-11-02 00:00] Guard #99 begins shift\n[1518-11-02 00:08] falls asleep\n[1518-11-02 00:09] wakes up\n[1518-11-03 00:00] Guard #99 begins shift\n[1518-11-03 00:08] falls asleep"

func guardID(source string) int64 {
	if source == "" {
		panic("Invalid guard")
	}
	for _, c := range source {
		if c < '0' || c > '9' {
			panic("Invalid guard")
		}
	}
	id, e := strconv.ParseInt(source, 10, 64)
	if e != nil || id <= 0 || id > 1000000000 {
		panic("Invalid guard")
	}
	return id
}
func Solve(source string, part int) int64 {
	type event struct {
		t time.Time
		s string
	}
	events := []event{}
	for _, l := range strings.Split(source, "\n") {
		l = strings.TrimSpace(l)
		if l == "" {
			continue
		}
		if len(l) < 20 || l[0] != '[' || l[17:19] != "] " {
			panic("Invalid event")
		}
		t, e := time.Parse("2006-01-02 15:04", l[1:17])
		if e != nil {
			panic(e)
		}
		if t.Year() < 1 {
			panic("Invalid year")
		}
		events = append(events, event{t, l[19:]})
	}
	sort.Slice(events, func(i, j int) bool { return events[i].t.Before(events[j].t) })
	if len(events) == 0 {
		panic("Missing events")
	}
	counts := map[int64][]int64{}
	var guard int64
	var asleep *time.Time
	for i, e := range events {
		if i > 0 && e.t.Equal(events[i-1].t) {
			panic("Duplicate timestamp")
		}
		if strings.HasPrefix(e.s, "Guard #") && strings.HasSuffix(e.s, " begins shift") {
			id := guardID(strings.TrimSuffix(strings.TrimPrefix(e.s, "Guard #"), " begins shift"))
			if asleep != nil {
				panic("Invalid shift transition")
			}
			guard = id
			if counts[id] == nil {
				counts[id] = make([]int64, 60)
			}
		} else if e.s == "falls asleep" {
			if guard == 0 || asleep != nil || e.t.Hour() != 0 {
				panic("Invalid sleep transition")
			}
			t := e.t
			asleep = &t
		} else if e.s == "wakes up" {
			if asleep == nil || e.t.Hour() != 0 || e.t.Format("2006-01-02") != asleep.Format("2006-01-02") {
				panic("Invalid wake transition")
			}
			for m := asleep.Minute(); m < e.t.Minute(); m++ {
				counts[guard][m]++
			}
			asleep = nil
		} else {
			panic("Invalid event")
		}
	}
	if asleep != nil {
		panic("Unfinished sleep")
	}
	ids := []int64{}
	for g := range counts {
		ids = append(ids, g)
	}
	sort.Slice(ids, func(i, j int) bool { return ids[i] < ids[j] })
	bestG, bestM, bestCount := ids[0], 0, int64(-1)
	if part == 1 {
		bestTotal := int64(-1)
		for _, g := range ids {
			var total int64
			for _, c := range counts[g] {
				total += c
			}
			if total > bestTotal {
				bestTotal = total
				bestG = g
			}
		}
		for m, c := range counts[bestG] {
			if c > bestCount {
				bestCount = c
				bestM = m
			}
		}
	} else {
		for _, g := range ids {
			for m, c := range counts[g] {
				if c > bestCount {
					bestCount = c
					bestG = g
					bestM = m
				}
			}
		}
	}
	return bestG * int64(bestM)
}
