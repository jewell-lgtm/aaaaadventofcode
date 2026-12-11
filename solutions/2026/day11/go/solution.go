package main

import (
	"strings"

	"solution/aoc"
)

// Both parts live here: Go compiles every file in the dir as one package, so shared
// helpers are just functions below. (_, _ = … keeps the empty template compiling; delete it.)

func part1(input string) any {
	lines := strings.Split(strings.TrimRight(input, "\n"), "\n")
	_, _ = lines, aoc.Example

	return 0
}

func part2(input string) any {
	lines := strings.Split(strings.TrimRight(input, "\n"), "\n")
	_, _ = lines, aoc.Example

	return 0
}
