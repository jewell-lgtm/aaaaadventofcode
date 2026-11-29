package main

import (
	"slices"
	"strconv"
	"strings"
)

// Two-sum with a set: for each entry, check whether its complement was already seen.
// Go has no set type; map[int]bool is the idiomatic stand-in.

func part1(input string) any {
	seen := map[int]bool{}
	for _, n := range parseEntries(input) {
		if seen[2020-n] {
			return n * (2020 - n)
		}
		seen[n] = true
	}
	return "no pair"
}

func parseEntries(input string) []int {
	var entries []int
	for _, field := range strings.Fields(input) {
		n, err := strconv.Atoi(field)
		if err != nil {
			panic(err)
		}
		entries = append(entries, n)
	}
	return entries
}

// Three-sum: sort once, then a two-pointer sweep for each first entry, O(n²).
// A switch with no tag reads like a chain of guards.

func part2(input string) any {
	entries := parseEntries(input)
	slices.Sort(entries)
	for i, a := range entries {
		lo, hi := i+1, len(entries)-1
		for lo < hi {
			switch sum := a + entries[lo] + entries[hi]; {
			case sum == 2020:
				return a * entries[lo] * entries[hi]
			case sum < 2020:
				lo++
			default:
				hi--
			}
		}
	}
	return "no triple"
}
