package solver

import (
	"strconv"
	"strings"
)

func Solve(source string, _ int) string {
	words := strings.Fields(source)
	if len(words) != 2 {
		panic("Expected two public keys")
	}
	keys := []int64{}
	for _, s := range words {
		for _, c := range s {
			if c < '0' || c > '9' {
				panic("Invalid public key")
			}
		}
		n, err := strconv.ParseInt(s, 10, 64)
		if err != nil || n <= 0 || n >= 20201227 {
			panic("Public key out of range")
		}
		keys = append(keys, n)
	}
	value, encryption := int64(1), int64(1)
	for loop := 0; loop < 20201227; loop++ {
		if value == keys[0] {
			return strconv.FormatInt(encryption, 10)
		}
		value = value * 7 % 20201227
		encryption = encryption * keys[1] % 20201227
	}
	panic("Public key outside subject subgroup")
}
func Check() {
	if Solve("5764801\n17807724", 1) != "14897079" || Solve("1\n7", 1) != "1" || Solve("7\n49", 1) != "49" {
		panic("Self-check failed")
	}
}
