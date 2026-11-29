package main

import (
	"crypto/md5"
	"encoding/hex"
	"strconv"
	"strings"
)

func part1(input string) any {
	key := strings.TrimRight(input, "\n")

	for n := 1; ; n++ {
		if isAdventCoin(key, strconv.Itoa(n)) {
			return n
		}
	}
}

func isAdventCoin(key string, rest string) bool {
	hashed := md5.Sum([]byte(key + rest))
	return strings.HasPrefix(hex.EncodeToString(hashed[:]), "00000")
}
