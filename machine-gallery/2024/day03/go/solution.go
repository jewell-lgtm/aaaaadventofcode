package main

import (
	"regexp"
	"strconv"
)

// Regex scan: find every well-formed mul(X,Y) and sum the products.
// regexp is RE2, so it's linear-time and has no backtracking surprises.

var mulPattern = regexp.MustCompile(`mul\((\d{1,3}),(\d{1,3})\)`)

func part1(input string) any {
	total := 0
	for _, m := range mulPattern.FindAllStringSubmatch(input, -1) {
		total += product(m[1], m[2])
	}
	return total
}

func product(a, b string) int {
	x, _ := strconv.Atoi(a)
	y, _ := strconv.Atoi(b)
	return x * y
}

// One alternation regex finds mul/do/don't in order; a flag toggles as we walk the matches.

var instructionPattern = regexp.MustCompile(`mul\((\d{1,3}),(\d{1,3})\)|do\(\)|don't\(\)`)

func part2(input string) any {
	total, enabled := 0, true
	for _, m := range instructionPattern.FindAllStringSubmatch(input, -1) {
		switch m[0] {
		case "do()":
			enabled = true
		case "don't()":
			enabled = false
		default:
			if enabled {
				total += product(m[1], m[2])
			}
		}
	}
	return total
}
