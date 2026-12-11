package aoc2016

import (
	"crypto/md5"
	"encoding/hex"
)

func Md5(text string) string {
	digest := md5.Sum([]byte(text))
	return hex.EncodeToString(digest[:])
}
