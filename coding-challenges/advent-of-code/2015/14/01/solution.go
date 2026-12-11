package main

import (
	"fmt"
	"os"
	"regexp"
	"strconv"
	"strings"
)

type racer struct{ speed, flying, resting int64 }

func parse(source string) []racer {
	pattern := regexp.MustCompile(`^\S+ can fly (\d+) km/s for (\d+) seconds, but then must rest for (\d+) seconds\.$`)
	var racers []racer
	for _, line := range strings.Split(source, "\n") {
		if strings.TrimSpace(line) == "" {
			continue
		}
		match := pattern.FindStringSubmatch(strings.TrimSpace(line))
		if match == nil {
			panic("Invalid reindeer")
		}
		var values [3]int64
		for i := range values {
			value, err := strconv.ParseInt(match[i+1], 10, 64)
			if err != nil {
				panic(err)
			}
			values[i] = value
		}
		racers = append(racers, racer{values[0], values[1], values[2]})
	}
	return racers
}

func distance(r racer, seconds int64) int64 {
	cycle := r.flying + r.resting
	return r.speed * (seconds/cycle*r.flying + min(r.flying, seconds%cycle))
}

func winningDistance(racers []racer, seconds int64) (int64, error) {
	if seconds < 0 || len(racers) == 0 {
		return 0, fmt.Errorf("invalid race")
	}
	var best int64
	for _, r := range racers {
		if r.speed < 0 || r.flying <= 0 || r.resting < 0 {
			return 0, fmt.Errorf("invalid reindeer")
		}
		best = max(best, distance(r, seconds))
	}
	return best, nil
}

func main() {
	sample := parse("Comet can fly 14 km/s for 10 seconds, but then must rest for 127 seconds.\nDancer can fly 16 km/s for 11 seconds, but then must rest for 162 seconds.")
	for _, test := range []struct{ seconds, want int64 }{{1000, 1120}, {2503, 2660}, {0, 0}} {
		if got, err := winningDistance(sample, test.seconds); err != nil || got != test.want {
			panic("Sample assertion failed")
		}
	}
	if distance(sample[0], 10) != 140 || distance(sample[0], 137) != 140 || distance(racer{2, 1, 0}, 3) != 6 {
		panic("Cycle assertion failed")
	}
	for _, test := range []struct {
		racers  []racer
		seconds int64
	}{{nil, 1}, {sample, -1}, {[]racer{{1, 0, 1}}, 1}} {
		if _, err := winningDistance(test.racers, test.seconds); err == nil {
			panic("Invalid race accepted")
		}
	}
	input, err := os.ReadFile("../input.txt")
	if err != nil {
		panic(err)
	}
	answer, err := winningDistance(parse(string(input)), 2503)
	if err != nil {
		panic(err)
	}
	fmt.Printf("Go: %d\n", answer)
}
