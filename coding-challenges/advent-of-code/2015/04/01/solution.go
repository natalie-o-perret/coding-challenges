package main

import (
	"crypto/md5"
	"fmt"
	"os"
	"path/filepath"
	"runtime"
	"strconv"
	"strings"
)

func findAdventCoin(secretKey string) int {
	if secretKey == "" || strings.ContainsAny(secretKey, "\r\n") {
		panic("expected one non-empty secret key")
	}
	for number := 1; ; number++ {
		text := secretKey + strconv.Itoa(number)
		hash := md5.Sum([]byte(text))
		// Five leading zero hex digits use two bytes and the next high nibble.
		if hash[0] == 0 && hash[1] == 0 && (hash[2]&0xF0) == 0 {
			return number
		}
	}
}

func main() {
	if findAdventCoin("abcdef") != 609043 {
		panic("Test failed: findAdventCoin(\"abcdef\") != 609043")
	}
	if findAdventCoin("pqrstuv") != 1048970 {
		panic("Test failed: findAdventCoin(\"pqrstuv\") != 1048970")
	}

	_, filename, _, ok := runtime.Caller(0)
	if !ok {
		panic("cannot locate solution.go")
	}
	dir := filepath.Dir(filename)
	inputPath := filepath.Join(dir, "..", "input.txt")
	content, err := os.ReadFile(inputPath)
	if err != nil {
		panic(err)
	}
	secretKey := strings.TrimSpace(string(content))

	result := findAdventCoin(secretKey)
	fmt.Printf("Go: %d\n", result)
}
