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
		if hash[0] == 0 && hash[1] == 0 && hash[2] == 0 {
			return number
		}
	}
}

func main() {
	if findAdventCoin("abcdef674283") != 9 {
		panic("Test failed: findAdventCoin(\"abcdef674283\") != 9")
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
