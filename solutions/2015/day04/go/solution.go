package main

import (
	"crypto/md5"
	"encoding/hex"
	"strconv"
	"strings"
)

func part1(input string) any {
	return lowestCoin(input, 5)
}

func part2(input string) any {
	return lowestCoin(input, 6)
}

func lowestCoin(input string, zeros int) int {
	key := strings.TrimRight(input, "\n")
	for n := 1; ; n++ {
		if isAdventCoin(key, strconv.Itoa(n), zeros) {
			return n
		}
	}
}

func isAdventCoin(key string, rest string, zeros int) bool {
	hashed := md5.Sum([]byte(key + rest))
	return strings.HasPrefix(hex.EncodeToString(hashed[:]), strings.Repeat("0", zeros))
}
