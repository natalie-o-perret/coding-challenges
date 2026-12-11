package day04

import (
	"regexp"
	"strconv"
	"strings"
)

func Solve(text string, part int) int64 {
	required := []string{"byr", "iyr", "eyr", "hgt", "hcl", "ecl", "pid"}
	digits := regexp.MustCompile(`^[0-9]{4}$`)
	year := func(s string, lo, hi int) bool {
		n, e := strconv.Atoi(s)
		return e == nil && digits.MatchString(s) && lo <= n && n <= hi
	}
	height := regexp.MustCompile(`^([0-9]+)(cm|in)$`)
	hair := regexp.MustCompile(`^#[0-9a-f]{6}$`)
	pid := regexp.MustCompile(`^[0-9]{9}$`)
	eye := regexp.MustCompile(`^(amb|blu|brn|gry|grn|hzl|oth)$`)
	valid := func(p map[string]string) bool {
		h := height.FindStringSubmatch(p["hgt"])
		if h == nil {
			return false
		}
		n, e := strconv.Atoi(h[1])
		if e != nil {
			return false
		}
		goodHeight := (h[2] == "cm" && n >= 150 && n <= 193) || (h[2] == "in" && n >= 59 && n <= 76)
		return year(p["byr"], 1920, 2002) && year(p["iyr"], 2010, 2020) && year(p["eyr"], 2020, 2030) && goodHeight && hair.MatchString(p["hcl"]) && pid.MatchString(p["pid"]) && eye.MatchString(p["ecl"])
	}
	var total int64
	p := map[string]string{}
	for _, line := range append(strings.Split(strings.ReplaceAll(text, "\r\n", "\n"), "\n"), "") {
		if strings.TrimSpace(line) == "" {
			complete := true
			for _, k := range required {
				if _, ok := p[k]; !ok {
					complete = false
				}
			}
			if complete && (part == 1 || valid(p)) {
				total++
			}
			p = map[string]string{}
		} else {
			for _, token := range strings.Fields(line) {
				kv := strings.Split(token, ":")
				if len(kv) != 2 || kv[1] == "" {
					panic("invalid field")
				}
				known := kv[0] == "cid"
				for _, k := range required {
					known = known || k == kv[0]
				}
				if _, ok := p[kv[0]]; ok || !known {
					panic("unknown or duplicate field")
				}
				p[kv[0]] = kv[1]
			}
		}
	}
	return total
}
