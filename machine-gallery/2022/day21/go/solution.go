package main

import (
	"strconv"
	"strings"
)

// Monkeys form an expression tree keyed by name; evaluate it recursively.
// A small struct with an op byte is enough; a zero op means a number leaf.

type job struct {
	value       int
	left, right string
	op          byte
}

type tribe map[string]job

func part1(input string) any {
	return parseTribe(input).eval("root")
}

func parseTribe(input string) tribe {
	t := tribe{}
	for _, line := range strings.Split(strings.TrimSpace(input), "\n") {
		name, expr, _ := strings.Cut(line, ": ")
		if fields := strings.Fields(expr); len(fields) == 3 {
			t[name] = job{left: fields[0], op: fields[1][0], right: fields[2]}
		} else {
			n, _ := strconv.Atoi(expr)
			t[name] = job{value: n}
		}
	}
	return t
}

func (t tribe) eval(name string) int {
	j := t[name]
	if j.op == 0 {
		return j.value
	}
	a, b := t.eval(j.left), t.eval(j.right)
	switch j.op {
	case '+':
		return a + b
	case '-':
		return a - b
	case '*':
		return a * b
	default:
		return a / b
	}
}

// humn appears once in the tree. Walk from root towards it, inverting each
// operation against the value of the other (fully known) subtree.

func part2(input string) any {
	t := parseTribe(input)
	root := t["root"]
	if t.hasHuman(root.left) {
		return t.solveFor(root.left, t.eval(root.right))
	}
	return t.solveFor(root.right, t.eval(root.left))
}

func (t tribe) hasHuman(name string) bool {
	if name == "humn" {
		return true
	}
	j := t[name]
	return j.op != 0 && (t.hasHuman(j.left) || t.hasHuman(j.right))
}

// solveFor returns the humn value that makes the subtree at name equal target.
func (t tribe) solveFor(name string, target int) int {
	if name == "humn" {
		return target
	}
	j := t[name]
	if t.hasHuman(j.left) {
		known := t.eval(j.right)
		switch j.op {
		case '+':
			return t.solveFor(j.left, target-known)
		case '-':
			return t.solveFor(j.left, target+known)
		case '*':
			return t.solveFor(j.left, target/known)
		default:
			return t.solveFor(j.left, target*known)
		}
	}
	known := t.eval(j.left)
	switch j.op {
	case '+':
		return t.solveFor(j.right, target-known)
	case '-':
		return t.solveFor(j.right, known-target)
	case '*':
		return t.solveFor(j.right, target/known)
	default:
		return t.solveFor(j.right, known/target)
	}
}
